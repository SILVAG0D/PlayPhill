import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/note_model.dart';
import '../models/saved_audio_model.dart';

abstract class NotesLocalDatasource {
  Future<SavedAudioModel> getOrCreateSavedAudio({
    required String audioPath,
    required String audioName,
    required Duration audioDuration,
  });

  Future<NoteModel> createNote({
    required int audioId,
    required String content,
    required Duration audioPosition,
  });

  Future<List<SavedAudioModel>> getSavedAudios();

  Future<List<NoteModel>> getNotesForAudio(int audioId);

  Future<void> deleteNote(int noteId);
}

class NotesLocalDatasourceImpl implements NotesLocalDatasource {
  Database? _db;

  Future<Database> get _database async {
    _db ??= await _openDatabase();
    return _db!;
  }

  Future<Database> _openDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbPath = p.join(dir.path, 'playphill_notes.db');
    return openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE saved_audios (
            id          INTEGER PRIMARY KEY AUTOINCREMENT,
            local_path  TEXT    NOT NULL,
            name        TEXT    NOT NULL,
            duration_ms INTEGER NOT NULL,
            created_at  INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE notes (
            id                INTEGER PRIMARY KEY AUTOINCREMENT,
            audio_id          INTEGER NOT NULL,
            content           TEXT    NOT NULL,
            audio_position_ms INTEGER NOT NULL,
            created_at        INTEGER NOT NULL,
            FOREIGN KEY (audio_id) REFERENCES saved_audios(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // Paths in SQLite are stored RELATIVE to the documents directory (e.g.
  // "audio/1234.mp3") so they survive iOS app reinstalls that change the
  // container UUID.  Absolute paths written by older builds are kept as-is
  // for backward compatibility.
  Future<String> _resolve(String stored) async {
    if (p.isAbsolute(stored)) return stored;
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, stored);
  }

  Future<String> _toRelative(String absolute) async {
    final dir = await getApplicationDocumentsDirectory();
    return p.relative(absolute, from: dir.path);
  }

  @override
  Future<SavedAudioModel> getOrCreateSavedAudio({
    required String audioPath,
    required String audioName,
    required Duration audioDuration,
  }) async {
    final db = await _database;
    final docsDir = await getApplicationDocumentsDirectory();

    // Dedup by name — return the existing record if this audio was already saved.
    final existing = await db.query(
      'saved_audios',
      where: 'name = ?',
      whereArgs: [audioName],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      final absolutePath = await _resolve(existing.first['local_path'] as String);
      return SavedAudioModel.fromMap({
        ...existing.first,
        'local_path': absolutePath,
      });
    }

    // audioPath is already a permanent path in our documents directory
    // (set by AudioLocalDatasource.pickAndLoadAudio which copies immediately).
    // If for some reason it's not (e.g. loaded via loadFromPath), copy now.
    String localAbsolutePath;
    if (audioPath.startsWith(docsDir.path)) {
      localAbsolutePath = audioPath;
    } else {
      final audioDir = Directory(p.join(docsDir.path, 'audio'));
      if (!await audioDir.exists()) {
        await audioDir.create(recursive: true);
      }
      final ext = p.extension(audioPath);
      final fileName = '${DateTime.now().millisecondsSinceEpoch}$ext';
      localAbsolutePath = p.join(audioDir.path, fileName);
      await File(audioPath).copy(localAbsolutePath);
    }

    // Store the relative path so it stays valid across reinstalls.
    final relativePath = await _toRelative(localAbsolutePath);

    final now = DateTime.now();
    final id = await db.insert('saved_audios', {
      'local_path': relativePath,
      'name': audioName,
      'duration_ms': audioDuration.inMilliseconds,
      'created_at': now.millisecondsSinceEpoch,
    });

    return SavedAudioModel(
      id: id,
      localPath: localAbsolutePath, // absolute for in-memory use
      name: audioName,
      duration: audioDuration,
      createdAt: now,
    );
  }

  @override
  Future<NoteModel> createNote({
    required int audioId,
    required String content,
    required Duration audioPosition,
  }) async {
    final db = await _database;
    final now = DateTime.now();
    final id = await db.insert('notes', {
      'audio_id': audioId,
      'content': content,
      'audio_position_ms': audioPosition.inMilliseconds,
      'created_at': now.millisecondsSinceEpoch,
    });
    return NoteModel(
      id: id,
      audioId: audioId,
      content: content,
      audioPosition: audioPosition,
      createdAt: now,
    );
  }

  @override
  Future<List<SavedAudioModel>> getSavedAudios() async {
    final db = await _database;
    final rows = await db.query('saved_audios', orderBy: 'created_at DESC');
    final result = <SavedAudioModel>[];
    for (final row in rows) {
      final id = row['id'] as int;
      final noteRows = await db.query(
        'notes',
        where: 'audio_id = ?',
        whereArgs: [id],
        orderBy: 'audio_position_ms ASC',
      );
      final absolutePath = await _resolve(row['local_path'] as String);
      result.add(SavedAudioModel.fromMap(
        {...row, 'local_path': absolutePath},
        notes: noteRows.map(NoteModel.fromMap).toList(),
      ));
    }
    return result;
  }

  @override
  Future<List<NoteModel>> getNotesForAudio(int audioId) async {
    final db = await _database;
    final rows = await db.query(
      'notes',
      where: 'audio_id = ?',
      whereArgs: [audioId],
      orderBy: 'audio_position_ms ASC',
    );
    return rows.map(NoteModel.fromMap).toList();
  }

  @override
  Future<void> deleteNote(int noteId) async {
    final db = await _database;
    await db.delete('notes', where: 'id = ?', whereArgs: [noteId]);
  }
}
