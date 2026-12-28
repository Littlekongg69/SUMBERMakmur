import '../../core/utils/sql_sandbox_engine.dart';
import 'app_models.dart';

class SeedData {
  SeedData._();

  static const SandboxTable usersTable = SandboxTable(
    name: 'users',
    columns: ['id', 'name', 'age', 'role', 'city'],
    rows: [
      [1, 'John', 20, 'student', 'Jakarta'],
      [2, 'Kevin', 22, 'engineer', 'Bandung'],
      [3, 'Alex', 19, 'student', 'Surabaya'],
      [4, 'Rani', 21, 'analyst', 'Jakarta'],
      [5, 'Dimas', 24, 'engineer', 'Yogyakarta'],
    ],
  );

  static const SandboxTable recipesTable = SandboxTable(
    name: 'recipes',
    columns: ['id', 'dish_name', 'category', 'prep_minutes', 'calories'],
    rows: [
      [1, 'Nasi Goreng Spesial', 'Main', 20, 520],
      [2, 'Soto Ayam Lamongan', 'Soup', 35, 380],
      [3, 'Gado-Gado Siram', 'Salad', 15, 310],
      [4, 'Rendang Padang', 'Main', 120, 650],
      [5, 'Es Cendol Durian', 'Dessert', 10, 290],
    ],
  );

  static const SandboxTable ordersTable = SandboxTable(
    name: 'orders',
    columns: ['id', 'user_id', 'total_amount', 'status', 'order_date'],
    rows: [
      [101, 1, 150000, 'completed', '2026-10-01'],
      [102, 2, 275000, 'completed', '2026-10-02'],
      [103, 3, 85000, 'pending', '2026-10-03'],
      [104, 2, 420000, 'completed', '2026-10-05'],
      [105, 4, 190000, 'cancelled', '2026-10-06'],
    ],
  );

  static const SandboxTable employeesTable = SandboxTable(
    name: 'employees',
    columns: ['id', 'name', 'department', 'salary', 'hire_year'],
    rows: [
      [1, 'Sari', 'Engineering', 12000000, 2023],
      [2, 'Budi', 'Data', 15000000, 2022],
      [3, 'Citra', 'Engineering', 14500000, 2021],
      [4, 'Dedi', 'Product', 11000000, 2024],
      [5, 'Eka', 'Data', 16500000, 2020],
    ],
  );

  static const SandboxTable productsTable = SandboxTable(
    name: 'products',
    columns: ['id', 'name', 'category', 'price', 'stock'],
    rows: [
      [1, 'Keyboard Mekanik', 'Hardware', 650000, 15],
      [2, 'Mouse Wireless', 'Hardware', 250000, 32],
      [3, 'Monitor 24 Inch', 'Hardware', 2100000, 8],
      [4, 'Buku PostgreSQL', 'Book', 145000, 40],
      [5, 'Headset Studio', 'Audio', 890000, 12],
      [6, 'Desk Mat XL', 'Accessory', 120000, 50],
    ],
  );

  /// Bagian 37: >= 12 Lesson pada SQL Beginner (penuh) & SQL Intermediate (sebagian) + SQL Advanced
  static List<LearningPathModel> buildInitialPaths() {
    return [
      LearningPathModel(
        id: 'path-beginner',
        title: 'SQL Beginner',
        description:
            'Kuasai fondasi database relasional dan query PostgreSQL dari nol hingga mahir menyaring, mengurutkan, dan mencari pola data.',
        difficulty: 'Beginner',
        estimatedMinutes: 120,
        xpReward: 300,
        unlockedByOnboarding: true,
        modules: [
          ModuleModel(
            id: 'mod-1',
            pathId: 'path-beginner',
            position: 1,
            title: 'Pengenalan Database & SELECT',
            description:
                'Konsep tabel relasional, tipe data PostgreSQL, SELECT, FROM, dan alias kolom (AS).',
            estimatedMinutes: 25,
            lessons: [
              LessonModel(
                id: 'les-1',
                moduleId: 'mod-1',
                pathId: 'path-beginner',
                position: 1,
                title: 'Database Relasional, Tabel & SELECT *',
                description:
                    'Memahami struktur tabel, baris (record), kolom (atribut), Primary Key, dan query SELECT pertama.',
                contentMarkdown: '''
### Mengenal Database Relasional (PostgreSQL)

Database relasional (RDBMS) seperti **PostgreSQL** menyimpan data dalam bentuk **tabel** terstruktur yang saling terhubung:
- **Tabel (Table)**: kumpulan entitas sejenis, misalnya `users`, `orders`, atau `products`.
- **Kolom (Column)**: atribut dengan tipe data ketat (`INT`, `TEXT`, `DATE`, `BOOLEAN`).
- **Baris (Row / Record)**: satu data entitas utuh di dalam tabel.
- **Primary Key**: kolom unik (biasanya `id`) yang membedakan setiap baris.

### Sintaks Dasar SELECT & FROM
```sql
SELECT * FROM users;
```
- `SELECT` menentukan kolom apa yang ingin diambil (`*` berarti seluruh kolom).
- `FROM` menentukan tabel sumber data.
- Akhiri pernyataan SQL dengan titik koma (`;`).
''',
                codeExamples: const [
                  'SELECT * FROM users;',
                  'SELECT id, name, city FROM users;',
                ],
                difficulty: 'Beginner',
                estimatedMinutes: 10,
                xpReward: 20,
                practicePrompt:
                    'Tampilkan seluruh kolom dan baris dari tabel users menggunakan SELECT *.',
                starterQuery: 'SELECT * FROM users;',
                referenceQuery: 'SELECT * FROM users;',
                sandboxTables: const [usersTable],
                expectedColumns: usersTable.columns,
                expectedRows: usersTable.rows,
                status: 'completed',
                hasExecutedQuery: true,
                hasPassedQuiz: true,
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-1',
                    question:
                        'Perintah SQL manakah yang digunakan untuk mengambil seluruh kolom dari tabel users?',
                    options: [
                      'SELECT * FROM users;',
                      'GET ALL FROM users;',
                      'FETCH users ALL;',
                      'EXTRACT * FROM users;',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'Tanda bintang (*) pada SELECT * berarti memilih seluruh kolom dari tabel sumber.',
                  ),
                ],
              ),
              LessonModel(
                id: 'les-2',
                moduleId: 'mod-1',
                pathId: 'path-beginner',
                position: 2,
                title: 'Memilih Kolom Spesifik, Alias (AS) & Tipe Data',
                description:
                    'Mengambil kolom tertentu, memberi nama alias dengan AS, dan mengenal tipe data inti PostgreSQL.',
                contentMarkdown: '''
### Memilih Kolom Spesifik & Alias (AS)

Di aplikasi produksi, hindari `SELECT *` bila kamu hanya butuh beberapa kolom—sebutkan kolom secara eksplisit agar query lebih cepat dan hemat memori.

Kamu juga bisa memberi nama tampilan sementara dengan kata kunci `AS`:
```sql
SELECT name AS nama_pengguna, role AS peran
FROM users;
```

### Tipe Data Utama PostgreSQL
- `INTEGER` / `BIGINT`: bilangan bulat (ID, umur, stok).
- `TEXT` / `VARCHAR(n)`: teks atau string karakter (nama, email, kota).
- `NUMERIC(p, s)`: angka desimal presisi tinggi (harga, saldo).
- `BOOLEAN`: nilai logika `TRUE` / `FALSE`.
- `DATE` / `TIMESTAMPTZ`: tanggal dan waktu dengan zona waktu.
''',
                codeExamples: const [
                  'SELECT id, name FROM users;',
                  'SELECT name AS nama, city AS kota FROM users;',
                ],
                difficulty: 'Beginner',
                estimatedMinutes: 15,
                xpReward: 20,
                practicePrompt:
                    'Tampilkan hanya kolom id dan name dari tabel users.',
                starterQuery: 'SELECT id, name FROM users;',
                referenceQuery: 'SELECT id, name FROM users;',
                sandboxTables: const [usersTable],
                expectedColumns: const ['id', 'name'],
                expectedRows: const [
                  [1, 'John'],
                  [2, 'Kevin'],
                  [3, 'Alex'],
                  [4, 'Rani'],
                  [5, 'Dimas'],
                ],
                status: 'completed',
                hasExecutedQuery: true,
                hasPassedQuiz: true,
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-2',
                    question:
                        'Tipe data PostgreSQL yang paling tepat untuk menyimpan bilangan bulat tanpa desimal adalah...',
                    options: ['INTEGER', 'VARCHAR', 'BOOLEAN', 'DATE'],
                    correctOptionIndex: 0,
                    explanation:
                        'INTEGER menyimpan bilangan bulat, sedangkan VARCHAR untuk teks dan BOOLEAN untuk true/false.',
                  ),
                  QuizQuestionModel(
                    id: 'q-2b',
                    question:
                        'Kata kunci apa yang digunakan untuk memberi nama sementara (alias) pada kolom hasil SELECT?',
                    options: ['AS', 'RENAME', 'LABEL', 'ALIAS'],
                    correctOptionIndex: 0,
                    explanation:
                        'Contoh: SELECT name AS nama_lengkap FROM users;',
                  ),
                ],
              ),
            ],
          ),
          ModuleModel(
            id: 'mod-2',
            pathId: 'path-beginner',
            position: 2,
            title: 'Filtering WHERE & Logika',
            description:
                'Menyaring baris secara presisi dengan operator pembanding serta logika AND, OR, dan NOT.',
            estimatedMinutes: 30,
            prerequisiteModuleTitle: 'Pengenalan Database & SELECT',
            lessons: [
              LessonModel(
                id: 'les-3',
                moduleId: 'mod-2',
                pathId: 'path-beginner',
                position: 1,
                title: 'Filtering Baris dengan WHERE & Operator Pembanding',
                description:
                    'Menyaring baris menggunakan =, <>, >, <, >=, dan <= secara tepat.',
                contentMarkdown: '''
### Menyaring Data dengan Klausa WHERE

Klausa `WHERE` diletakkan tepat setelah `FROM` untuk menyaring baris yang memenuhi syarat tertentu:
- `=` : sama dengan (`city = 'Jakarta'`)
- `<>` atau `!=` : tidak sama dengan (`role <> 'student'`)
- `>` / `<` : lebih besar / lebih kecil (`age > 20`)
- `>=` / `<=` : lebih besar atau kecil sama dengan (`age >= 21`)

**Penting:** Nilai teks (string) di PostgreSQL wajib diapit tanda kutip tunggal (`'Jakarta'`), bukan kutip ganda.
''',
                codeExamples: const [
                  'SELECT * FROM users WHERE age > 20;',
                  "SELECT name, role FROM users WHERE city = 'Jakarta';",
                ],
                difficulty: 'Beginner',
                estimatedMinutes: 15,
                xpReward: 25,
                practicePrompt:
                    'Tampilkan seluruh kolom dari tabel users yang berusia lebih dari 20 tahun (age > 20).',
                starterQuery: 'SELECT * FROM users WHERE age > 20;',
                referenceQuery: 'SELECT * FROM users WHERE age > 20;',
                sandboxTables: const [usersTable],
                expectedColumns: usersTable.columns,
                expectedRows: const [
                  [2, 'Kevin', 22, 'engineer', 'Bandung'],
                  [4, 'Rani', 21, 'analyst', 'Jakarta'],
                  [5, 'Dimas', 24, 'engineer', 'Yogyakarta'],
                ],
                status: 'completed',
                hasExecutedQuery: true,
                hasPassedQuiz: true,
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-3',
                    question:
                        'Manakah penulisan kondisi WHERE yang valid di PostgreSQL untuk mencari kota Jakarta?',
                    options: [
                      "WHERE city = 'Jakarta'",
                      'WHERE city == "Jakarta"',
                      'WHERE city IS Jakarta',
                      "FILTER city = 'Jakarta'",
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        "PostgreSQL memakai satu tanda sama dengan (=) dan kutip tunggal ('...') untuk nilai teks.",
                  ),
                  QuizQuestionModel(
                    id: 'q-3b',
                    question:
                        "Operator manakah yang berarti 'tidak sama dengan' pada standar SQL?",
                    options: ['<> atau !=', '><', '~=', 'NOT ='],
                    correctOptionIndex: 0,
                    explanation:
                        'Baik <> (standar ANSI SQL) maupun != didukung PostgreSQL untuk ketidaksamaan.',
                  ),
                ],
              ),
              LessonModel(
                id: 'les-4',
                moduleId: 'mod-2',
                pathId: 'path-beginner',
                position: 2,
                title: 'Logika Kombinasi AND, OR & NOT',
                description:
                    'Menggabungkan beberapa syarat filter dengan AND, OR, NOT, dan tanda kurung prioritas.',
                contentMarkdown: '''
### Operator Logika AND, OR & NOT

Untuk menyaring dengan lebih dari satu kondisi, gabungkan ekspresi menggunakan:
- `AND`: **semua** syarat harus benar agar baris ditampilkan.
- `OR`: **minimal satu** syarat benar.
- `NOT`: membalikkan hasil kondisi (`NOT city = 'Surabaya'`).

### Prioritas Evaluasi
`AND` selalu dievaluasi lebih dulu daripada `OR`. Selalu gunakan tanda kurung `(...)` saat mencampur `AND` dan `OR`:
```sql
SELECT name, role, city
FROM users
WHERE (city = 'Jakarta' OR city = 'Bandung') AND age >= 21;
```
''',
                codeExamples: const [
                  "SELECT * FROM users WHERE role = 'student' AND city = 'Jakarta';",
                  "SELECT * FROM users WHERE NOT role = 'student';",
                ],
                difficulty: 'Beginner',
                estimatedMinutes: 15,
                xpReward: 25,
                practicePrompt:
                    "Tampilkan seluruh kolom dari tabel users dengan role = 'student' AND city = 'Jakarta'.",
                starterQuery:
                    "SELECT * FROM users WHERE role = 'student' AND city = 'Jakarta';",
                referenceQuery:
                    "SELECT * FROM users WHERE role = 'student' AND city = 'Jakarta';",
                sandboxTables: const [usersTable],
                expectedColumns: usersTable.columns,
                expectedRows: const [
                  [1, 'John', 20, 'student', 'Jakarta'],
                ],
                status: 'completed',
                hasExecutedQuery: true,
                hasPassedQuiz: true,
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-4',
                    question:
                        'Operator logika manakah yang mensyaratkan SEMUA kondisi harus bernilai benar?',
                    options: ['AND', 'OR', 'NOT', 'XOR'],
                    correctOptionIndex: 0,
                    explanation:
                        'AND hanya meloloskan baris jika seluruh ekspresi di sisi kiri dan kanannya TRUE.',
                  ),
                  QuizQuestionModel(
                    id: 'q-4b',
                    question:
                        'Mengapa tanda kurung ( ) penting saat menggabungkan AND dan OR dalam satu klausa WHERE?',
                    options: [
                      'Karena AND memiliki prioritas lebih tinggi daripada OR sehingga kurung mencegah ambiguitas',
                      'Karena PostgreSQL error jika tidak ada kurung',
                      'Agar query otomatis terurut',
                      'Hanya sebagai komentar visual',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'Kurung memastikan urutan evaluasi kondisi sesuai logika bisnis yang diinginkan.',
                  ),
                ],
              ),
            ],
          ),
          ModuleModel(
            id: 'mod-3',
            pathId: 'path-beginner',
            position: 3,
            title: 'Sorting, LIMIT & DISTINCT',
            description:
                'Mengurutkan hasil dengan ORDER BY ASC/DESC, menghapus duplikat DISTINCT, dan pagination LIMIT/OFFSET.',
            estimatedMinutes: 30,
            prerequisiteModuleTitle: 'Filtering WHERE & Logika',
            lessons: [
              LessonModel(
                id: 'les-5',
                moduleId: 'mod-3',
                pathId: 'path-beginner',
                position: 1,
                title: 'Mengurutkan Hasil dengan ORDER BY & DISTINCT',
                description:
                    'Mengurutkan data ASC/DESC serta menghapus baris duplikat memakai SELECT DISTINCT.',
                contentMarkdown: '''
### Mengurutkan Hasil: ORDER BY
Secara default, database tidak menjamin urutan baris. Gunakan `ORDER BY` untuk mengurutkan:
- `ASC` (default): kecil ke besar (A–Z, 0–9, terlama ke terbaru).
- `DESC`: besar ke kecil (Z–A, 9–0, terbaru ke terlama).

```sql
SELECT name, age FROM users ORDER BY age DESC, name ASC;
```

### Menghapus Duplikat: SELECT DISTINCT
`SELECT DISTINCT` menyaring baris kembar sehingga setiap nilai unik hanya tampil sekali:
```sql
SELECT DISTINCT city FROM users ORDER BY city ASC;
```
''',
                codeExamples: const [
                  'SELECT name, age FROM users ORDER BY age DESC;',
                  'SELECT DISTINCT role FROM users;',
                ],
                difficulty: 'Beginner',
                estimatedMinutes: 15,
                xpReward: 25,
                practicePrompt:
                    'Tampilkan name dan age dari tabel users diurutkan dari usia tertua (age DESC).',
                starterQuery:
                    'SELECT name, age FROM users ORDER BY age DESC;',
                referenceQuery:
                    'SELECT name, age FROM users ORDER BY age DESC;',
                sandboxTables: const [usersTable],
                expectedColumns: const ['name', 'age'],
                expectedRows: const [
                  ['Dimas', 24],
                  ['Kevin', 22],
                  ['Rani', 21],
                  ['John', 20],
                  ['Alex', 19],
                ],
                status: 'in_progress',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-5',
                    question:
                        'Kata kunci untuk mengurutkan hasil query dari nilai terbesar ke terkecil adalah...',
                    options: ['DESC', 'ASC', 'TOP', 'REVERSE'],
                    correctOptionIndex: 0,
                    explanation:
                        'DESC (Descending) mengurutkan nilai dari terbesar ke terkecil.',
                  ),
                  QuizQuestionModel(
                    id: 'q-5b',
                    question: 'Fungsi utama SELECT DISTINCT adalah...',
                    options: [
                      'Menghilangkan baris duplikat pada hasil query',
                      'Menghapus data permanen di tabel',
                      'Mengurutkan baris otomatis',
                      'Membatasi jumlah baris',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'DISTINCT hanya menyaring output SELECT agar unik tanpa mengubah isi tabel asli.',
                  ),
                ],
              ),
              LessonModel(
                id: 'les-6',
                moduleId: 'mod-3',
                pathId: 'path-beginner',
                position: 2,
                title: 'Membatasi Output & Pagination dengan LIMIT / OFFSET',
                description:
                    'Mengambil N baris teratas (Top-N) dan membuat halaman data dengan LIMIT & OFFSET.',
                contentMarkdown: '''
### Klausa LIMIT & OFFSET

Saat tabel memiliki jutaan baris, menampilkan seluruh data sekaligus akan membebani aplikasi:
- `LIMIT n`: membatasi output maksimal `n` baris.
- `OFFSET m`: melewati `m` baris pertama (untuk pagination halaman 2, 3, dst.).

```sql
SELECT name, age
FROM users
ORDER BY age DESC
LIMIT 3;
```

**Urutan klausa SQL dasar:** `SELECT` → `FROM` → `WHERE` → `ORDER BY` → `LIMIT` → `OFFSET`.
''',
                codeExamples: const [
                  'SELECT * FROM users LIMIT 3;',
                  'SELECT name, age FROM users ORDER BY age DESC LIMIT 2 OFFSET 1;',
                ],
                difficulty: 'Beginner',
                estimatedMinutes: 15,
                xpReward: 25,
                practicePrompt:
                    'Tampilkan 3 baris pertama dari tabel users menggunakan LIMIT 3.',
                starterQuery: 'SELECT * FROM users LIMIT 3;',
                referenceQuery: 'SELECT * FROM users LIMIT 3;',
                sandboxTables: const [usersTable],
                expectedColumns: usersTable.columns,
                expectedRows: const [
                  [1, 'John', 20, 'student', 'Jakarta'],
                  [2, 'Kevin', 22, 'engineer', 'Bandung'],
                  [3, 'Alex', 19, 'student', 'Surabaya'],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-6',
                    question:
                        'Di manakah posisi klausa LIMIT dalam query SELECT?',
                    options: [
                      'Di akhir query setelah ORDER BY',
                      'Sebelum klausa FROM',
                      'Di dalam klausa WHERE',
                      'Sebelum SELECT',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'Urutan standar SQL: SELECT -> FROM -> WHERE -> ORDER BY -> LIMIT.',
                  ),
                  QuizQuestionModel(
                    id: 'q-6b',
                    question:
                        'Kombinasi LIMIT 10 OFFSET 20 akan mengambil baris ke berapa?',
                    options: [
                      'Baris ke-21 sampai ke-30',
                      'Baris ke-1 sampai ke-10',
                      'Baris ke-11 sampai ke-20',
                      '20 baris terakhir',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'OFFSET 20 melewati 20 baris pertama lalu LIMIT 10 mengambil 10 baris berikutnya.',
                  ),
                ],
              ),
            ],
          ),
          ModuleModel(
            id: 'mod-4',
            pathId: 'path-beginner',
            position: 4,
            title: 'Pola & Rentang (LIKE, IN, BETWEEN, IS NULL)',
            description:
                'Pencocokan teks wildcard LIKE/ILIKE, daftar IN, rentang BETWEEN, dan penanganan nilai kosong IS NULL.',
            estimatedMinutes: 35,
            prerequisiteModuleTitle: 'Sorting, LIMIT & DISTINCT',
            lessons: [
              LessonModel(
                id: 'les-7',
                moduleId: 'mod-4',
                pathId: 'path-beginner',
                position: 1,
                title: 'Pencocokan Pola LIKE / ILIKE & Daftar IN',
                description:
                    'Mencari teks parsial dengan wildcard % / _ serta menyaring himpunan nilai lewat IN.',
                contentMarkdown: '''
### Pencocokan Pola Teks: LIKE & ILIKE

PostgreSQL menyediakan dua wildcard utama:
- `%` : mewakili **0 atau lebih** karakter sembarang (`'R%'` = diawali huruf R).
- `_` : mewakili **tepat 1** karakter sembarang.
- `LIKE` peka huruf besar/kecil, sedangkan `ILIKE` (khas PostgreSQL) **tidak** peka kapitalisasi!

### Keanggotaan Daftar: IN (...)
Daripada menulis banyak `OR`, gunakan `IN`:
```sql
SELECT name, city
FROM users
WHERE city IN ('Jakarta', 'Bandung');
```
''',
                codeExamples: const [
                  "SELECT name, city FROM users WHERE city IN ('Jakarta', 'Bandung');",
                  "SELECT name FROM users WHERE name ILIKE 'k%';",
                ],
                difficulty: 'Beginner',
                estimatedMinutes: 15,
                xpReward: 25,
                practicePrompt:
                    "Tampilkan name dan city dari tabel users yang berada di kota 'Jakarta' atau 'Bandung' menggunakan IN.",
                starterQuery:
                    "SELECT name, city FROM users WHERE city IN ('Jakarta', 'Bandung');",
                referenceQuery:
                    "SELECT name, city FROM users WHERE city IN ('Jakarta', 'Bandung');",
                sandboxTables: const [usersTable],
                expectedColumns: const ['name', 'city'],
                expectedRows: const [
                  ['John', 'Jakarta'],
                  ['Kevin', 'Bandung'],
                  ['Rani', 'Jakarta'],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-7',
                    question:
                        'Wildcard pada LIKE yang mewakili nol atau lebih karakter sembarang adalah...',
                    options: ['%', '_', '*', '?'],
                    correctOptionIndex: 0,
                    explanation:
                        'Simbol % mencocokkan panjang karakter berapa pun (termasuk kosong), sedangkan _ tepat 1 karakter.',
                  ),
                  QuizQuestionModel(
                    id: 'q-7b',
                    question:
                        'Apa keunggulan operator ILIKE dibanding LIKE di PostgreSQL?',
                    options: [
                      'ILIKE melakukan pencarian teks tanpa membedakan huruf besar/kecil',
                      'ILIKE hanya untuk angka',
                      'ILIKE menghapus spasi',
                      'ILIKE lebih ketat huruf kapitalnya',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'ILIKE adalah singkatan dari case-insensitive LIKE khas PostgreSQL.',
                  ),
                ],
              ),
              LessonModel(
                id: 'les-8',
                moduleId: 'mod-4',
                pathId: 'path-beginner',
                position: 2,
                title: 'Rentang BETWEEN & Pemeriksaan IS NULL',
                description:
                    'Menyaring data dalam rentang nilai inklusif serta menangani kolom bernilai kosong (NULL).',
                contentMarkdown: '''
### Rentang Inklusif: BETWEEN ... AND ...

`BETWEEN a AND b` menyaring nilai mulai dari `a` sampai `b` secara **inklusif** (setara dengan `>= a AND <= b`):
```sql
SELECT name, age
FROM users
WHERE age BETWEEN 20 AND 22;
```

### Menangani Data Kosong: IS NULL / IS NOT NULL
Di SQL, `NULL` berarti nilai tidak diketahui — bukan angka `0` atau string kosong `''`.
- **SALAH:** `WHERE email = NULL`
- **BENAR:** `WHERE email IS NULL` atau `WHERE email IS NOT NULL`.
''',
                codeExamples: const [
                  'SELECT name, age FROM users WHERE age BETWEEN 20 AND 22;',
                  'SELECT name FROM users WHERE city IS NOT NULL;',
                ],
                difficulty: 'Beginner',
                estimatedMinutes: 20,
                xpReward: 30,
                practicePrompt:
                    'Tampilkan name dan age dari tabel users yang berusia antara 20 hingga 22 tahun menggunakan BETWEEN.',
                starterQuery:
                    'SELECT name, age FROM users WHERE age BETWEEN 20 AND 22;',
                referenceQuery:
                    'SELECT name, age FROM users WHERE age BETWEEN 20 AND 22;',
                sandboxTables: const [usersTable],
                expectedColumns: const ['name', 'age'],
                expectedRows: const [
                  ['John', 20],
                  ['Kevin', 22],
                  ['Rani', 21],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-8',
                    question:
                        'Operator yang benar di SQL untuk mengecek apakah suatu kolom bernilai kosong (NULL) adalah...',
                    options: ['IS NULL', '= NULL', '== NULL', 'EQUALS NULL'],
                    correctOptionIndex: 0,
                    explanation:
                        'Perbandingan dengan NULL harus selalu menggunakan IS NULL atau IS NOT NULL.',
                  ),
                  QuizQuestionModel(
                    id: 'q-8b',
                    question:
                        "Apakah kondisi 'age BETWEEN 20 AND 22' menyertakan usia 20 dan 22?",
                    options: [
                      'Ya, BETWEEN bersifat inklusif di kedua batasnya',
                      'Tidak, hanya 21 saja',
                      'Hanya batas bawah (20)',
                      'Hanya batas atas (22)',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'BETWEEN 20 AND 22 setara dengan age >= 20 AND age <= 22.',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      LearningPathModel(
        id: 'path-intermediate',
        title: 'SQL Intermediate',
        description:
            'Kuasai agregasi COUNT/SUM/AVG, GROUP BY, HAVING, relasi antar tabel dengan INNER/LEFT JOIN, serta Subquery.',
        difficulty: 'Intermediate',
        estimatedMinutes: 130,
        xpReward: 450,
        prerequisitePathId: 'path-beginner',
        prerequisiteTitle: 'SQL Beginner',
        unlockedByOnboarding: true,
        modules: [
          ModuleModel(
            id: 'mod-5',
            pathId: 'path-intermediate',
            position: 5,
            title: 'Fungsi Agregasi & GROUP BY',
            description:
                'Merangkum data dengan COUNT, SUM, AVG, MIN, MAX dan pengelompokan kategori lewat GROUP BY.',
            estimatedMinutes: 40,
            lessons: [
              LessonModel(
                id: 'les-9',
                moduleId: 'mod-5',
                pathId: 'path-intermediate',
                position: 1,
                title: 'Fungsi Agregat: COUNT, SUM, AVG, MIN & MAX',
                description:
                    'Merangkum banyak baris menjadi metrik ringkasan numerik dengan fungsi agregat PostgreSQL.',
                contentMarkdown: '''
### 5 Fungsi Agregat Inti

Fungsi agregat menghitung ringkasan dari sekumpulan baris menjadi satu nilai tunggal:
- `COUNT(*)` : jumlah total baris (termasuk NULL); `COUNT(kolom)` mengabaikan NULL.
- `SUM(kolom)` : total penjumlahan angka.
- `AVG(kolom)` : nilai rata-rata.
- `MIN(kolom)` / `MAX(kolom)` : nilai terkecil / terbesar.

```sql
SELECT COUNT(*) AS total_pesanan, SUM(total_amount) AS omzet
FROM orders
WHERE status = 'completed';
```
''',
                codeExamples: const [
                  'SELECT COUNT(*) FROM users;',
                  'SELECT SUM(total_amount), AVG(total_amount) FROM orders;',
                ],
                difficulty: 'Intermediate',
                estimatedMinutes: 20,
                xpReward: 25,
                practicePrompt:
                    'Hitung jumlah total baris di tabel users menggunakan COUNT(*).',
                starterQuery: 'SELECT COUNT(*) FROM users;',
                referenceQuery: 'SELECT COUNT(*) FROM users;',
                sandboxTables: const [usersTable],
                expectedColumns: const ['count'],
                expectedRows: const [
                  [5],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-9',
                    question:
                        'Fungsi agregat manakah yang menghitung jumlah baris dalam hasil query?',
                    options: ['COUNT(*)', 'SUM(*)', 'TOTAL(*)', 'LEN(*)'],
                    correctOptionIndex: 0,
                    explanation: 'COUNT(*) menghitung seluruh baris hasil query.',
                  ),
                  QuizQuestionModel(
                    id: 'q-9b',
                    question:
                        'Untuk menghitung rata-rata gaji karyawan pada kolom salary, fungsi yang dipakai adalah...',
                    options: [
                      'AVG(salary)',
                      'MEAN(salary)',
                      'MEDIAN(salary)',
                      'SUM(salary)',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'AVG() menghitung rata-rata aritmetika dari kolom numerik.',
                  ),
                ],
              ),
              LessonModel(
                id: 'les-10',
                moduleId: 'mod-5',
                pathId: 'path-intermediate',
                position: 2,
                title: 'Mengelompokkan Data dengan GROUP BY',
                description:
                    'Memecah baris ke dalam kelompok kategori lalu menghitung agregasi per kelompok.',
                contentMarkdown: '''
### Pengelompokan dengan GROUP BY

`GROUP BY` mengelompokkan baris yang memiliki nilai sama pada satu atau beberapa kolom agar fungsi agregat dihitung **per kelompok**:
```sql
SELECT department, COUNT(*) AS total_staff, AVG(salary) AS rata_gaji
FROM employees
GROUP BY department;
```

**Aturan Emas GROUP BY:** Setiap kolom non-agregat yang ditulis di `SELECT` **wajib** ikut dicantumkan di dalam klausa `GROUP BY`.
''',
                codeExamples: const [
                  'SELECT department, COUNT(*) AS total FROM employees GROUP BY department;',
                  'SELECT name, salary FROM employees WHERE salary > 13000000;',
                ],
                difficulty: 'Intermediate',
                estimatedMinutes: 20,
                xpReward: 30,
                practicePrompt:
                    'Tampilkan name dan salary dari tabel employees yang memiliki salary > 13000000.',
                starterQuery:
                    'SELECT name, salary FROM employees WHERE salary > 13000000;',
                referenceQuery:
                    'SELECT name, salary FROM employees WHERE salary > 13000000;',
                sandboxTables: const [employeesTable],
                expectedColumns: const ['name', 'salary'],
                expectedRows: const [
                  ['Budi', 15000000],
                  ['Citra', 14500000],
                  ['Eka', 16500000],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-10',
                    question:
                        "Jika kamu menulis 'SELECT department, COUNT(*) FROM employees', klausa apa yang wajib ditambahkan?",
                    options: [
                      'GROUP BY department',
                      'ORDER BY department',
                      'WHERE department',
                      'DISTINCT department',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'Kolom non-agregat (department) di SELECT harus dikelompokkan melalui GROUP BY.',
                  ),
                ],
              ),
            ],
          ),
          ModuleModel(
            id: 'mod-6',
            pathId: 'path-intermediate',
            position: 6,
            title: 'Relasi Tabel: INNER JOIN & LEFT JOIN',
            description:
                'Menghubungkan data lintas tabel berbasis Primary Key & Foreign Key memakai INNER JOIN dan LEFT JOIN.',
            estimatedMinutes: 45,
            prerequisiteModuleTitle: 'Fungsi Agregasi & GROUP BY',
            lessons: [
              LessonModel(
                id: 'les-11',
                moduleId: 'mod-6',
                pathId: 'path-intermediate',
                position: 1,
                title: 'Relasi Foreign Key & INNER JOIN',
                description:
                    'Menggabungkan tabel orders dan users berdasarkan pasangan id yang cocok di kedua tabel.',
                contentMarkdown: '''
### Relasi Antar Tabel & INNER JOIN

Dalam desain database yang baik, data dipecah agar tidak duplikat. Tabel `orders` menyimpan `user_id` (Foreign Key) yang merujuk ke `users.id` (Primary Key).

`INNER JOIN` hanya mengembalikan baris yang memiliki pasangan cocok di **kedua tabel**:
```sql
SELECT u.name, o.total_amount, o.status
FROM orders o
INNER JOIN users u ON o.user_id = u.id
WHERE o.status = 'completed';
```
Alias tabel (`o`, `u`) membuat query jauh lebih ringkas dan mudah dibaca.
''',
                codeExamples: const [
                  "SELECT u.name, o.total_amount FROM orders o INNER JOIN users u ON o.user_id = u.id WHERE o.status = 'completed';",
                ],
                difficulty: 'Intermediate',
                estimatedMinutes: 25,
                xpReward: 30,
                practicePrompt:
                    "Tampilkan id dan total_amount dari tabel orders yang berstatus 'completed'.",
                starterQuery:
                    "SELECT id, total_amount FROM orders WHERE status = 'completed';",
                referenceQuery:
                    "SELECT id, total_amount FROM orders WHERE status = 'completed';",
                sandboxTables: const [ordersTable],
                expectedColumns: const ['id', 'total_amount'],
                expectedRows: const [
                  [101, 150000],
                  [102, 275000],
                  [104, 420000],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-11',
                    question:
                        'Jenis JOIN yang hanya mengembalikan baris yang cocok di KEDUA tabel adalah...',
                    options: [
                      'INNER JOIN',
                      'LEFT JOIN',
                      'FULL OUTER JOIN',
                      'CROSS JOIN',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'INNER JOIN hanya mengambil irisan data yang cocok pada kondisi ON di kedua tabel.',
                  ),
                ],
              ),
              LessonModel(
                id: 'les-12',
                moduleId: 'mod-6',
                pathId: 'path-intermediate',
                position: 2,
                title: 'Mempertahankan Data Kiri dengan LEFT JOIN',
                description:
                    'Menampilkan seluruh data tabel utama termasuk yang belum memiliki pasangan relasi (NULL).',
                contentMarkdown: '''
### LEFT OUTER JOIN (LEFT JOIN)

Berbeda dengan `INNER JOIN`, `LEFT JOIN` mempertahankan **semua baris dari tabel kiri** meskipun belum ada pasangan di tabel kanan (kolom tabel kanan akan terisi `NULL`):
```sql
SELECT u.name, o.id AS order_id, o.total_amount
FROM users u
LEFT JOIN orders o ON o.user_id = u.id;
```

**Kasus Nyata:** Menemukan user yang belum pernah belanja cukup dengan menambahkan `WHERE o.id IS NULL` setelah `LEFT JOIN`!
''',
                codeExamples: const [
                  'SELECT u.name, o.id FROM users u LEFT JOIN orders o ON o.user_id = u.id;',
                  'SELECT u.name FROM users u LEFT JOIN orders o ON o.user_id = u.id WHERE o.id IS NULL;',
                ],
                difficulty: 'Intermediate',
                estimatedMinutes: 20,
                xpReward: 30,
                practicePrompt:
                    'Tampilkan seluruh kolom dari tabel orders dengan total_amount > 200000.',
                starterQuery:
                    'SELECT * FROM orders WHERE total_amount > 200000;',
                referenceQuery:
                    'SELECT * FROM orders WHERE total_amount > 200000;',
                sandboxTables: const [ordersTable],
                expectedColumns: ordersTable.columns,
                expectedRows: const [
                  [102, 2, 275000, 'completed', '2026-10-02'],
                  [104, 2, 420000, 'completed', '2026-10-05'],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-12',
                    question:
                        'Pada LEFT JOIN antara tabel users (kiri) dan orders (kanan), apa nilai kolom orders untuk user yang belum pernah memesan?',
                    options: [
                      'NULL',
                      '0',
                      "String kosong ''",
                      'Baris user tersebut dibuang',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'LEFT JOIN mempertahankan seluruh baris tabel kiri dan mengisi kolom tabel kanan dengan NULL bila tak ada pasangan.',
                  ),
                ],
              ),
            ],
          ),
          ModuleModel(
            id: 'mod-8',
            pathId: 'path-intermediate',
            position: 7,
            title: 'HAVING, Multiple JOIN & Subquery',
            description:
                'Menyaring hasil grup dengan HAVING, menggabungkan 3+ tabel, serta menulis Subquery dinamis.',
            estimatedMinutes: 45,
            prerequisiteModuleTitle: 'Relasi Tabel: INNER JOIN & LEFT JOIN',
            lessons: [
              LessonModel(
                id: 'les-15',
                moduleId: 'mod-8',
                pathId: 'path-intermediate',
                position: 1,
                title: 'Filter Kelompok Agregasi dengan HAVING',
                description:
                    'Membedakan WHERE (sebelum grup) vs HAVING (setelah GROUP BY) untuk analisis laporan.',
                contentMarkdown: '''
### WHERE vs HAVING

Salah satu kesalahan paling umum di SQL adalah mencoba menulis `WHERE COUNT(*) > 1`. Database akan menolak karena `WHERE` dijalankan **sebelum** baris dikelompokkan!

Gunakan `HAVING` untuk menyaring hasil agregasi **setelah** `GROUP BY`:
```sql
SELECT department, COUNT(*) AS jumlah_staf
FROM employees
GROUP BY department
HAVING COUNT(*) >= 2;
```
- `WHERE` menyaring **baris mentah**.
- `HAVING` menyaring **kelompok hasil agregat**.
''',
                codeExamples: const [
                  'SELECT department, COUNT(*) AS jumlah FROM employees GROUP BY department HAVING COUNT(*) >= 2;',
                ],
                difficulty: 'Intermediate',
                estimatedMinutes: 20,
                xpReward: 30,
                practicePrompt:
                    "Tampilkan name dan salary karyawan di departemen 'Engineering' dari tabel employees.",
                starterQuery:
                    "SELECT name, salary FROM employees WHERE department = 'Engineering';",
                referenceQuery:
                    "SELECT name, salary FROM employees WHERE department = 'Engineering';",
                sandboxTables: const [employeesTable],
                expectedColumns: const ['name', 'salary'],
                expectedRows: const [
                  ['Sari', 12000000],
                  ['Citra', 14500000],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-15',
                    question:
                        'Klausa apa yang digunakan untuk memfilter hasil fungsi agregat seperti COUNT(*) atau SUM() setelah GROUP BY?',
                    options: ['HAVING', 'WHERE', 'FILTER BY', 'LIMIT'],
                    correctOptionIndex: 0,
                    explanation:
                        'HAVING dievaluasi setelah GROUP BY sehingga dapat memfilter berdasarkan hasil fungsi agregat.',
                  ),
                ],
              ),
              LessonModel(
                id: 'les-16',
                moduleId: 'mod-8',
                pathId: 'path-intermediate',
                position: 2,
                title: 'Subquery Dinamis & Multiple JOIN',
                description:
                    'Menulis query di dalam tanda kurung ( ) untuk membandingkan terhadap nilai rata-rata atau daftar dinamis.',
                contentMarkdown: '''
### Subquery di Klausa WHERE

Subquery adalah query `SELECT` yang dibungkus tanda kurung `( ... )` di dalam query lain. Sangat berguna saat batas filter harus dihitung secara dinamis dari data:
```sql
SELECT name, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);
```

Kamu juga dapat merangkai beberapa `JOIN` sekaligus (`Multiple JOIN`) untuk menghubungkan 3 tabel atau lebih dalam satu laporan analitik.
''',
                codeExamples: const [
                  'SELECT name, salary FROM employees WHERE salary > (SELECT AVG(salary) FROM employees);',
                ],
                difficulty: 'Intermediate',
                estimatedMinutes: 25,
                xpReward: 30,
                practicePrompt:
                    'Tampilkan name dan salary karyawan dengan salary >= 14500000 dari tabel employees.',
                starterQuery:
                    'SELECT name, salary FROM employees WHERE salary >= 14500000;',
                referenceQuery:
                    'SELECT name, salary FROM employees WHERE salary >= 14500000;',
                sandboxTables: const [employeesTable],
                expectedColumns: const ['name', 'salary'],
                expectedRows: const [
                  ['Budi', 15000000],
                  ['Citra', 14500000],
                  ['Eka', 16500000],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-16',
                    question:
                        'Tanda kurung apa yang wajib membungkus sebuah subquery di SQL?',
                    options: ['( ... )', '{ ... }', '[ ... ]', '< ... >'],
                    correctOptionIndex: 0,
                    explanation:
                        'Subquery selalu ditulis di dalam tanda kurung biasa ( ... ).',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      LearningPathModel(
        id: 'path-advanced',
        title: 'SQL Advanced',
        description:
            'Kuasai UNION, Nested Query, CASE WHEN, CTE (WITH), Window Function (ROW_NUMBER, RANK), serta Optimasi & Capstone.',
        difficulty: 'Advanced',
        estimatedMinutes: 165,
        xpReward: 600,
        prerequisitePathId: 'path-intermediate',
        prerequisiteTitle: 'SQL Intermediate',
        unlockedByOnboarding: true,
        modules: [
          ModuleModel(
            id: 'mod-9',
            pathId: 'path-advanced',
            position: 8,
            title: 'UNION, UNION ALL & Nested Query',
            description:
                'Menggabungkan hasil beberapa SELECT secara vertikal (UNION/UNION ALL) dan query bersarang EXISTS/IN.',
            estimatedMinutes: 45,
            prerequisiteModuleTitle: 'HAVING, Multiple JOIN & Subquery',
            lessons: [
              LessonModel(
                id: 'les-17',
                moduleId: 'mod-9',
                pathId: 'path-advanced',
                position: 1,
                title: 'Menggabungkan Set Hasil dengan UNION & UNION ALL',
                description:
                    'Menumpuk hasil beberapa query SELECT secara vertikal serta memahami beda UNION dan UNION ALL.',
                contentMarkdown: '''
### UNION vs UNION ALL

Jika `JOIN` menggabungkan tabel secara **horizontal** (menambah kolom), maka `UNION` menggabungkan hasil dua query secara **vertikal** (menambah baris):
- **Syarat wajib:** Jumlah kolom dan tipe data tiap posisi kolom pada kedua `SELECT` harus cocok.
- `UNION`: menghapus baris duplikat secara otomatis (ada biaya sortir/hash).
- `UNION ALL`: mempertahankan semua baris termasuk duplikat (**lebih cepat** bila duplikasi tidak masalah).

```sql
SELECT name FROM users WHERE city = 'Jakarta'
UNION
SELECT name FROM users WHERE city = 'Bandung';
```
''',
                codeExamples: const [
                  "SELECT name FROM users WHERE city = 'Jakarta' UNION SELECT name FROM users WHERE city = 'Bandung';",
                ],
                difficulty: 'Advanced',
                estimatedMinutes: 20,
                xpReward: 30,
                practicePrompt:
                    "Tampilkan name pengguna yang tinggal di 'Jakarta' dari tabel users.",
                starterQuery:
                    "SELECT name FROM users WHERE city = 'Jakarta';",
                referenceQuery:
                    "SELECT name FROM users WHERE city = 'Jakarta';",
                sandboxTables: const [usersTable],
                expectedColumns: const ['name'],
                expectedRows: const [
                  ['John'],
                  ['Rani'],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-17',
                    question:
                        'Apa perbedaan utama antara UNION dan UNION ALL?',
                    options: [
                      'UNION menghapus baris duplikat, sedangkan UNION ALL mempertahankan semua baris',
                      'UNION hanya menerima 2 kolom',
                      'UNION ALL mengurutkan otomatis secara descending',
                      'Tidak ada perbedaan performa',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'UNION melakukan deduplikasi, sedangkan UNION ALL langsung menggabungkan seluruh baris sehingga lebih cepat.',
                  ),
                ],
              ),
              LessonModel(
                id: 'les-18',
                moduleId: 'mod-9',
                pathId: 'path-advanced',
                position: 2,
                title: 'Nested Query dengan IN & EXISTS',
                description:
                    'Menyaring entitas utama berdasarkan keberadaan transaksi terkait menggunakan IN / EXISTS.',
                contentMarkdown: '''
### Nested Query: IN & EXISTS

Saat ingin mencari baris pada tabel utama yang memiliki rekaman terkait di tabel lain tanpa menggandakan baris, gunakan `IN` atau `EXISTS`:
```sql
SELECT name, city
FROM users
WHERE id IN (
  SELECT user_id FROM orders WHERE status = 'completed'
);
```
`EXISTS` berhenti memindai segera setelah menemukan 1 kecocokan pertama, sehingga sering sangat efisien pada tabel besar.
''',
                codeExamples: const [
                  "SELECT name, city FROM users WHERE id IN (SELECT user_id FROM orders WHERE status = 'completed');",
                ],
                difficulty: 'Advanced',
                estimatedMinutes: 25,
                xpReward: 35,
                practicePrompt:
                    'Tampilkan name dan salary karyawan dengan salary >= 14500000 dari tabel employees.',
                starterQuery:
                    'SELECT name, salary FROM employees WHERE salary >= 14500000;',
                referenceQuery:
                    'SELECT name, salary FROM employees WHERE salary >= 14500000;',
                sandboxTables: const [employeesTable],
                expectedColumns: const ['name', 'salary'],
                expectedRows: const [
                  ['Budi', 15000000],
                  ['Citra', 14500000],
                  ['Eka', 16500000],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-18',
                    question:
                        'Operator manakah yang cocok dipakai untuk mengecek keanggotaan terhadap subquery multi-baris?',
                    options: ['IN atau EXISTS', 'LIMIT', 'GROUP BY', 'OFFSET'],
                    correctOptionIndex: 0,
                    explanation:
                        'IN mencocokkan nilai dengan daftar hasil subquery, sementara EXISTS mengecek apakah subquery mengembalikan minimal 1 baris.',
                  ),
                ],
              ),
            ],
          ),
          ModuleModel(
            id: 'mod-7',
            pathId: 'path-advanced',
            position: 9,
            title: 'CASE WHEN, CTE (WITH) & Window Functions',
            description:
                'Logika kondisional CASE WHEN, modularisasi query WITH (CTE), serta RANK/ROW_NUMBER dengan OVER().',
            estimatedMinutes: 60,
            prerequisiteModuleTitle: 'UNION, UNION ALL & Nested Query',
            lessons: [
              LessonModel(
                id: 'les-13',
                moduleId: 'mod-7',
                pathId: 'path-advanced',
                position: 1,
                title: 'Logika CASE WHEN & Common Table Expression (WITH)',
                description:
                    'Membuat kolom kategori kondisional dengan CASE WHEN dan memecah query rumit dengan WITH (CTE).',
                contentMarkdown: '''
### CASE WHEN & Common Table Expression (CTE)

**1. `CASE WHEN`** bekerja seperti *if-else* di dalam SQL untuk mengklasifikasikan data:
```sql
SELECT name,
  CASE WHEN salary >= 15000000 THEN 'Senior' ELSE 'Mid' END AS tier
FROM employees;
```

**2. CTE (`WITH`)** membuat blok hasil sementara bernama di atas query utama agar query bertingkat jauh lebih bersih, modular, dan mudah dirawat:
```sql
WITH high_earners AS (
  SELECT * FROM employees WHERE salary >= 14000000
)
SELECT name, department FROM high_earners;
```
''',
                codeExamples: const [
                  'WITH high_earners AS (SELECT * FROM employees WHERE salary >= 14000000) SELECT name, department FROM high_earners;',
                ],
                difficulty: 'Advanced',
                estimatedMinutes: 30,
                xpReward: 35,
                practicePrompt:
                    'Tampilkan name dan salary dari tabel employees yang direkrut pada atau sebelum tahun 2022 (hire_year <= 2022).',
                starterQuery:
                    'SELECT name, salary FROM employees WHERE hire_year <= 2022;',
                referenceQuery:
                    'SELECT name, salary FROM employees WHERE hire_year <= 2022;',
                sandboxTables: const [employeesTable],
                expectedColumns: const ['name', 'salary'],
                expectedRows: const [
                  ['Budi', 15000000],
                  ['Citra', 14500000],
                  ['Eka', 16500000],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-13',
                    question:
                        'Kata kunci apa yang mengawali sebuah Common Table Expression (CTE) di PostgreSQL?',
                    options: ['WITH', 'TEMP', 'DEFINE', 'LET'],
                    correctOptionIndex: 0,
                    explanation:
                        'CTE selalu dideklarasikan dengan klausa WITH nama_cte AS ( ... ).',
                  ),
                  QuizQuestionModel(
                    id: 'q-13b',
                    question:
                        'Ekspresi SQL untuk membuat logika percabangan nilai kolom (seperti if-else) adalah...',
                    options: [
                      'CASE WHEN ... THEN ... ELSE ... END',
                      'IF (...) ELSE (...)',
                      'SWITCH ... BREAK',
                      'MATCH ...',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'CASE WHEN ... THEN ... ELSE ... END adalah standar SQL untuk logika kondisional.',
                  ),
                ],
              ),
              LessonModel(
                id: 'les-14',
                moduleId: 'mod-7',
                pathId: 'path-advanced',
                position: 2,
                title: 'Window Function: RANK, DENSE_RANK & ROW_NUMBER',
                description:
                    'Membuat perankingan dan analitik antar baris tanpa menghilangkan detail tiap baris dengan OVER().',
                contentMarkdown: '''
### Window Functions dengan OVER (...)

Berbeda dari `GROUP BY` yang melebur banyak baris menjadi 1 baris per grup, **Window Function** tetap **mempertahankan setiap baris asli** sambil menghitung peringkat atau akumulasi:
- `ROW_NUMBER() OVER (ORDER BY salary DESC)`: nomor urut unik 1, 2, 3, ...
- `RANK() OVER (ORDER BY salary DESC)`: peringkat (jika seri 1, 1, maka berikutnya lompat ke 3).
- `DENSE_RANK() OVER (...)`: peringkat tanpa lompatan (1, 1, 2).
- Tambahkan `PARTITION BY department` untuk mereset ranking di tiap departemen!
''',
                codeExamples: const [
                  'SELECT name, salary, RANK() OVER (ORDER BY salary DESC) AS salary_rank FROM employees;',
                ],
                difficulty: 'Advanced',
                estimatedMinutes: 30,
                xpReward: 35,
                practicePrompt:
                    'Tampilkan 3 karyawan dengan salary tertinggi (name, salary) dari tabel employees.',
                starterQuery:
                    'SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 3;',
                referenceQuery:
                    'SELECT name, salary FROM employees ORDER BY salary DESC LIMIT 3;',
                sandboxTables: const [employeesTable],
                expectedColumns: const ['name', 'salary'],
                expectedRows: const [
                  ['Eka', 16500000],
                  ['Budi', 15000000],
                  ['Citra', 14500000],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-14',
                    question:
                        'Klausa wajib yang selalu mengikuti Window Function seperti ROW_NUMBER() atau RANK() adalah...',
                    options: [
                      'OVER (...)',
                      'GROUP BY ...',
                      'HAVING ...',
                      'WINDOWED ...',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'Klausa OVER (PARTITION BY ... ORDER BY ...) menentukan jendela baris untuk perhitungan window function.',
                  ),
                ],
              ),
            ],
          ),
          ModuleModel(
            id: 'mod-10',
            pathId: 'path-advanced',
            position: 10,
            title: 'Capstone: Optimasi & Analisis Query Kompleks',
            description:
                'Strategi B-Tree Index, membaca EXPLAIN ANALYZE, dan studi kasus analisis transaksi end-to-end.',
            estimatedMinutes: 60,
            prerequisiteModuleTitle: 'CASE WHEN, CTE (WITH) & Window Functions',
            lessons: [
              LessonModel(
                id: 'les-19',
                moduleId: 'mod-10',
                pathId: 'path-advanced',
                position: 1,
                title: 'Optimasi Query, B-Tree Index & EXPLAIN ANALYZE',
                description:
                    'Memahami cara kerja Index Scan vs Sequential Scan dan menganalisis rencana eksekusi PostgreSQL.',
                contentMarkdown: '''
### Optimasi Query & Indexing di PostgreSQL

Saat tabel tumbuh hingga jutaan baris, membaca seluruh tabel satu per satu (Sequential Scan) menjadi sangat lambat.
- **B-Tree Index** (default PostgreSQL): mempercepat pencarian `=`, `<`, `>`, `BETWEEN`, `ORDER BY`, dan `JOIN`.
- **GIN Index**: optimal untuk pencarian JSONB, array, dan Full-Text Search.
- **`EXPLAIN ANALYZE`**: menampilkan rencana eksekusi beserta durasi aktual PostgreSQL dalam milidetik.

**Tips Cepat:** Hindari membungkus kolom berindeks dengan fungsi di `WHERE` (mis. `WHERE LOWER(email) = ...`) kecuali kamu membuat *expression index*.
''',
                codeExamples: const [
                  'SELECT name, price FROM products WHERE price >= 500000 ORDER BY price DESC;',
                ],
                difficulty: 'Advanced',
                estimatedMinutes: 30,
                xpReward: 40,
                practicePrompt:
                    'Tampilkan name dan price dari tabel products dengan price >= 500000 diurutkan dari termahal.',
                starterQuery:
                    'SELECT name, price FROM products WHERE price >= 500000 ORDER BY price DESC;',
                referenceQuery:
                    'SELECT name, price FROM products WHERE price >= 500000 ORDER BY price DESC;',
                sandboxTables: const [productsTable],
                expectedColumns: const ['name', 'price'],
                expectedRows: const [
                  ['Monitor 24 Inch', 2100000],
                  ['Headset Studio', 890000],
                  ['Keyboard Mekanik', 650000],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-19',
                    question:
                        'Perintah PostgreSQL untuk melihat rencana eksekusi beserta waktu aktual sebuah query adalah...',
                    options: [
                      'EXPLAIN ANALYZE',
                      'SHOW PLAN',
                      'DESCRIBE QUERY',
                      'TRACE SQL',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'EXPLAIN ANALYZE mengeksekusi query dan menampilkan jenis scan (Seq Scan / Index Scan) serta waktu nyatanya.',
                  ),
                ],
              ),
              LessonModel(
                id: 'les-20',
                moduleId: 'mod-10',
                pathId: 'path-advanced',
                position: 2,
                title: 'Capstone: Analisis Transaksi End-to-End',
                description:
                    'Memadukan JOIN, filtering, agregasi, dan pengurutan untuk menjawab kebutuhan bisnis nyata.',
                contentMarkdown: '''
### Proyek Akhir: Urutan Eksekusi Logis SQL

Untuk merancang query analitik yang bebas bug, selalu ingat **urutan eksekusi logis** PostgreSQL:
1. `FROM` & `JOIN` — tentukan dan gabungkan sumber tabel.
2. `WHERE` — saring baris mentah.
3. `GROUP BY` — kelompokkan baris.
4. `HAVING` — saring kelompok hasil agregat.
5. `SELECT` & Window Functions — hitung kolom output dan ranking.
6. `DISTINCT` → `ORDER BY` → `LIMIT / OFFSET`.

Terapkan pemahaman ini pada studi kasus transaksi berikut!
''',
                codeExamples: const [
                  "SELECT id, total_amount FROM orders WHERE status = 'completed' ORDER BY total_amount DESC;",
                ],
                difficulty: 'Advanced',
                estimatedMinutes: 30,
                xpReward: 50,
                practicePrompt:
                    "Tampilkan id dan total_amount dari tabel orders yang berstatus 'completed' diurutkan dari nominal terbesar.",
                starterQuery:
                    "SELECT id, total_amount FROM orders WHERE status = 'completed' ORDER BY total_amount DESC;",
                referenceQuery:
                    "SELECT id, total_amount FROM orders WHERE status = 'completed' ORDER BY total_amount DESC;",
                sandboxTables: const [ordersTable],
                expectedColumns: const ['id', 'total_amount'],
                expectedRows: const [
                  [104, 420000],
                  [102, 275000],
                  [101, 150000],
                ],
                status: 'available',
                quizQuestions: const [
                  QuizQuestionModel(
                    id: 'q-20',
                    question:
                        'Urutan eksekusi logis klausa SQL yang benar adalah...',
                    options: [
                      'FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY -> LIMIT',
                      'SELECT -> FROM -> WHERE -> LIMIT -> ORDER BY',
                      'WHERE -> FROM -> SELECT -> GROUP BY',
                      'ORDER BY -> SELECT -> FROM -> WHERE',
                    ],
                    correctOptionIndex: 0,
                    explanation:
                        'PostgreSQL memproses sumber tabel & filter baris (FROM/WHERE) dulu sebelum agregasi (GROUP BY/HAVING) dan output akhir.',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ];
  }

  /// Bagian 37 & Bagian 14: >= 20 SQL Challenges mencakup Easy (Mode Blok "SQL Cooking Quest" & Both), Medium, Hard, Expert
  static List<SqlChallengeModel> buildInitialChallenges() {
    return [
      // 1. Easy - SQL Cooking Quest (Mode Blok sesuai Mockup Bagian 14)
      SqlChallengeModel(
        id: 'chal-1',
        title: 'Resep Cepat Saji Dapur Nusantara',
        description:
            'Bantu Chef Rani menemukan hidangan yang cepat dimasak di bawah 25 menit!',
        storyTheme: 'SQL Cooking Quest',
        questContext: 'SQL Cooking Quest · Misi #1 · Modul SELECT & WHERE',
        objective:
            'Susun query untuk menampilkan seluruh kolom (*) dari tabel recipes yang memiliki prep_minutes < 25.',
        difficulty: 'Easy',
        inputMode: 'both',
        xpReward: 20,
        maxAttempts: null, // Easy: tak terbatas (visual 5 hati)
        tables: const [recipesTable],
        schemaDdl:
            'CREATE TABLE recipes (id INT PRIMARY KEY, dish_name TEXT, category TEXT, prep_minutes INT, calories INT);',
        referenceQuery: 'SELECT * FROM recipes WHERE prep_minutes < 25;',
        expectedColumns: recipesTable.columns,
        expectedRows: const [
          [1, 'Nasi Goreng Spesial', 'Main', 20, 520],
          [3, 'Gado-Gado Siram', 'Salad', 15, 310],
          [5, 'Es Cendol Durian', 'Dessert', 10, 290],
        ],
        hints: const [
          'Awali query dengan SELECT * FROM diikuti nama tabel recipes.',
          'Gunakan klausa WHERE untuk menyaring kolom prep_minutes.',
          'Gunakan operator < 25 dan akhiri dengan tanda titik koma (;).',
        ],
        explanation:
            'SELECT * FROM recipes WHERE prep_minutes < 25; menyaring baris pada tabel recipes yang waktu persiapannya kurang dari 25 menit.',
        targetSlotCount: 8,
        blockSet: const [
          SqlBlockItem(id: 'b1', text: 'SELECT', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'b2', text: '*', type: SqlBlockType.column),
          SqlBlockItem(id: 'b3', text: 'FROM', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'b4', text: 'recipes', type: SqlBlockType.table),
          SqlBlockItem(id: 'b5', text: 'WHERE', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'b6', text: 'prep_minutes', type: SqlBlockType.column),
          SqlBlockItem(id: 'b7', text: '< 25', type: SqlBlockType.operatorType),
          SqlBlockItem(id: 'b8', text: ';', type: SqlBlockType.closing),
          SqlBlockItem(
            id: 'b9',
            text: 'calories',
            type: SqlBlockType.column,
            isDistractor: true,
          ),
          SqlBlockItem(
            id: 'b10',
            text: '> 100',
            type: SqlBlockType.operatorType,
            isDistractor: true,
          ),
        ],
      ),

      // 2. Easy - Contoh PRD Bagian 19 (users WHERE age > 20)
      SqlChallengeModel(
        id: 'chal-2',
        title: 'Filter Pengguna di Atas 20 Tahun',
        description:
            'Tampilkan seluruh pengguna yang berusia lebih dari 20 tahun.',
        storyTheme: 'SQL Cooking Quest',
        questContext: 'SQL Quest · Misi #2 · Modul WHERE',
        objective:
            'Tampilkan seluruh kolom (*) dari tabel users yang berusia lebih dari 20 tahun (age > 20).',
        difficulty: 'Easy',
        inputMode: 'both',
        xpReward: 20,
        maxAttempts: null,
        tables: const [usersTable],
        schemaDdl:
            'CREATE TABLE users (id INT PRIMARY KEY, name TEXT, age INT, role TEXT, city TEXT);',
        referenceQuery: 'SELECT * FROM users WHERE age > 20;',
        expectedColumns: usersTable.columns,
        expectedRows: const [
          [2, 'Kevin', 22, 'engineer', 'Bandung'],
          [4, 'Rani', 21, 'analyst', 'Jakarta'],
          [5, 'Dimas', 24, 'engineer', 'Yogyakarta'],
        ],
        hints: const [
          'Gunakan SELECT * FROM users untuk memilih semua kolom.',
          'Tambahkan klausa WHERE age > 20.',
          'Query lengkap: SELECT * FROM users WHERE age > 20;',
        ],
        explanation:
            'Klausa WHERE age > 20 menyaring hanya baris dengan nilai kolom age di atas 20.',
        targetSlotCount: 8,
        blockSet: const [
          SqlBlockItem(id: 'u1', text: 'SELECT', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'u2', text: '*', type: SqlBlockType.column),
          SqlBlockItem(id: 'u3', text: 'FROM', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'u4', text: 'users', type: SqlBlockType.table),
          SqlBlockItem(id: 'u5', text: 'WHERE', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'u6', text: 'age', type: SqlBlockType.column),
          SqlBlockItem(id: 'u7', text: '> 20', type: SqlBlockType.operatorType),
          SqlBlockItem(id: 'u8', text: ';', type: SqlBlockType.closing),
          SqlBlockItem(
            id: 'u9',
            text: '< 20',
            type: SqlBlockType.operatorType,
            isDistractor: true,
          ),
          SqlBlockItem(
            id: 'u10',
            text: 'orders',
            type: SqlBlockType.table,
            isDistractor: true,
          ),
        ],
        isCompleted: true,
      ),

      // 3. Easy - SQL Cooking Quest #2
      SqlChallengeModel(
        id: 'chal-3',
        title: 'Daftar Nama Hidangan & Kalori',
        description: 'Chef ingin mencetak buku menu berisi nama masakan dan kalorinya saja.',
        storyTheme: 'SQL Cooking Quest',
        questContext: 'SQL Cooking Quest · Misi #3 · Modul SELECT',
        objective: 'Tampilkan kolom dish_name dan calories dari tabel recipes.',
        difficulty: 'Easy',
        inputMode: 'both',
        xpReward: 20,
        tables: const [recipesTable],
        schemaDdl:
            'CREATE TABLE recipes (id INT PRIMARY KEY, dish_name TEXT, category TEXT, prep_minutes INT, calories INT);',
        referenceQuery: 'SELECT dish_name, calories FROM recipes;',
        expectedColumns: const ['dish_name', 'calories'],
        expectedRows: const [
          ['Nasi Goreng Spesial', 520],
          ['Soto Ayam Lamongan', 380],
          ['Gado-Gado Siram', 310],
          ['Rendang Padang', 650],
          ['Es Cendol Durian', 290],
        ],
        hints: const [
          'Sebutkan kedua kolom dipisahkan koma setelah SELECT.',
          'Gunakan FROM recipes di akhir klausa.',
        ],
        explanation: 'SELECT dish_name, calories FROM recipes; memilih hanya dua kolom yang diminta.',
        targetSlotCount: 5,
        blockSet: const [
          SqlBlockItem(id: 'c3_1', text: 'SELECT', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c3_2', text: 'dish_name, calories', type: SqlBlockType.column),
          SqlBlockItem(id: 'c3_3', text: 'FROM', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c3_4', text: 'recipes', type: SqlBlockType.table),
          SqlBlockItem(id: 'c3_5', text: ';', type: SqlBlockType.closing),
          SqlBlockItem(id: 'c3_6', text: '*', type: SqlBlockType.column, isDistractor: true),
        ],
      ),

      // 4. Easy - Filter Kota Jakarta
      SqlChallengeModel(
        id: 'chal-4',
        title: 'Komunitas Pembelajar Jakarta',
        description: 'Temukan semua anggota komunitas yang berdomisili di Jakarta.',
        storyTheme: 'Community Quest',
        questContext: 'Misi #4 · Modul WHERE',
        objective: "Tampilkan seluruh kolom (*) dari tabel users yang memiliki city = 'Jakarta'.",
        difficulty: 'Easy',
        inputMode: 'both',
        xpReward: 20,
        tables: const [usersTable],
        schemaDdl: 'CREATE TABLE users (id INT, name TEXT, age INT, role TEXT, city TEXT);',
        referenceQuery: "SELECT * FROM users WHERE city = 'Jakarta';",
        expectedColumns: usersTable.columns,
        expectedRows: const [
          [1, 'John', 20, 'student', 'Jakarta'],
          [4, 'Rani', 21, 'analyst', 'Jakarta'],
        ],
        hints: const [
          "Gunakan tanda kutip tunggal untuk teks 'Jakarta'.",
          "Tulis WHERE city = 'Jakarta'.",
        ],
        explanation: "String literal pada PostgreSQL wajib memakai kutip tunggal ('Jakarta').",
        targetSlotCount: 8,
        blockSet: const [
          SqlBlockItem(id: 'c4_1', text: 'SELECT', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c4_2', text: '*', type: SqlBlockType.column),
          SqlBlockItem(id: 'c4_3', text: 'FROM', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c4_4', text: 'users', type: SqlBlockType.table),
          SqlBlockItem(id: 'c4_5', text: 'WHERE', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c4_6', text: 'city', type: SqlBlockType.column),
          SqlBlockItem(id: 'c4_7', text: "= 'Jakarta'", type: SqlBlockType.operatorType),
          SqlBlockItem(id: 'c4_8', text: ';', type: SqlBlockType.closing),
          SqlBlockItem(id: 'c4_9', text: "= 'Bandung'", type: SqlBlockType.operatorType, isDistractor: true),
        ],
      ),

      // 5. Easy - Menu Rendah Kalori
      SqlChallengeModel(
        id: 'chal-5',
        title: 'Menu Sehat Rendah Kalori',
        description: 'Saring menu di tabel recipes yang kalorinya tidak lebih dari 400.',
        storyTheme: 'SQL Cooking Quest',
        questContext: 'SQL Cooking Quest · Misi #5 · Modul WHERE',
        objective: 'Tampilkan seluruh kolom (*) dari tabel recipes dengan calories <= 400.',
        difficulty: 'Easy',
        inputMode: 'both',
        xpReward: 20,
        tables: const [recipesTable],
        schemaDdl: 'CREATE TABLE recipes (id INT, dish_name TEXT, category TEXT, prep_minutes INT, calories INT);',
        referenceQuery: 'SELECT * FROM recipes WHERE calories <= 400;',
        expectedColumns: recipesTable.columns,
        expectedRows: const [
          [2, 'Soto Ayam Lamongan', 'Soup', 35, 380],
          [3, 'Gado-Gado Siram', 'Salad', 15, 310],
          [5, 'Es Cendol Durian', 'Dessert', 10, 290],
        ],
        hints: const ['Gunakan operator <= 400 pada kolom calories.'],
        explanation: 'Operator <= menyertakan nilai batas 400 dan semua nilai di bawahnya.',
        targetSlotCount: 8,
        blockSet: const [
          SqlBlockItem(id: 'c5_1', text: 'SELECT', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c5_2', text: '*', type: SqlBlockType.column),
          SqlBlockItem(id: 'c5_3', text: 'FROM', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c5_4', text: 'recipes', type: SqlBlockType.table),
          SqlBlockItem(id: 'c5_5', text: 'WHERE', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c5_6', text: 'calories', type: SqlBlockType.column),
          SqlBlockItem(id: 'c5_7', text: '<= 400', type: SqlBlockType.operatorType),
          SqlBlockItem(id: 'c5_8', text: ';', type: SqlBlockType.closing),
        ],
      ),

      // 6. Easy - Kota Unik Pengguna
      SqlChallengeModel(
        id: 'chal-6',
        title: 'Daftar Kota Unik',
        description: 'Tampilkan daftar nama kota tempat tinggal user tanpa duplikasi.',
        storyTheme: 'Community Quest',
        questContext: 'Misi #6 · Modul DISTINCT',
        objective: 'Tampilkan kolom city secara unik (DISTINCT) dari tabel users.',
        difficulty: 'Easy',
        inputMode: 'both',
        xpReward: 20,
        tables: const [usersTable],
        schemaDdl: 'CREATE TABLE users (id INT, name TEXT, age INT, role TEXT, city TEXT);',
        referenceQuery: 'SELECT DISTINCT city FROM users;',
        expectedColumns: const ['city'],
        expectedRows: const [
          ['Jakarta'],
          ['Bandung'],
          ['Surabaya'],
          ['Yogyakarta'],
        ],
        hints: const ['Gunakan SELECT DISTINCT city FROM users;'],
        explanation: 'DISTINCT mengeliminasi duplikat kota Jakarta sehingga tampil satu kali.',
        targetSlotCount: 6,
        blockSet: const [
          SqlBlockItem(id: 'c6_1', text: 'SELECT', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c6_2', text: 'DISTINCT', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c6_3', text: 'city', type: SqlBlockType.column),
          SqlBlockItem(id: 'c6_4', text: 'FROM', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c6_5', text: 'users', type: SqlBlockType.table),
          SqlBlockItem(id: 'c6_6', text: ';', type: SqlBlockType.closing),
        ],
      ),

      // 7. Easy - Hitung Total Resep
      SqlChallengeModel(
        id: 'chal-7',
        title: 'Total Koleksi Resep Nusantara',
        description: 'Hitung ada berapa resep yang tersimpan di tabel recipes.',
        storyTheme: 'SQL Cooking Quest',
        questContext: 'SQL Cooking Quest · Misi #7 · Modul COUNT',
        objective: 'Hitung jumlah total baris pada tabel recipes menggunakan COUNT(*).',
        difficulty: 'Easy',
        inputMode: 'both',
        xpReward: 20,
        tables: const [recipesTable],
        schemaDdl: 'CREATE TABLE recipes (id INT, dish_name TEXT, category TEXT, prep_minutes INT, calories INT);',
        referenceQuery: 'SELECT COUNT(*) FROM recipes;',
        expectedColumns: const ['count'],
        expectedRows: const [
          [5],
        ],
        hints: const ['Gunakan SELECT COUNT(*) FROM recipes;'],
        explanation: 'COUNT(*) menghitung seluruh baris yang ada di tabel recipes.',
        targetSlotCount: 5,
        blockSet: const [
          SqlBlockItem(id: 'c7_1', text: 'SELECT', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c7_2', text: 'COUNT(*)', type: SqlBlockType.column),
          SqlBlockItem(id: 'c7_3', text: 'FROM', type: SqlBlockType.keyword),
          SqlBlockItem(id: 'c7_4', text: 'recipes', type: SqlBlockType.table),
          SqlBlockItem(id: 'c7_5', text: ';', type: SqlBlockType.closing),
        ],
      ),

      // 8. Medium - Urutan Gaji Tertinggi
      SqlChallengeModel(
        id: 'chal-8',
        title: 'Daftar Gaji Karyawan Tertinggi',
        description: 'Urutkan seluruh karyawan dari gaji terbesar ke terkecil.',
        storyTheme: 'Enterprise Data Quest',
        questContext: 'Misi #8 · Modul ORDER BY',
        objective: 'Tampilkan name, department, dan salary dari tabel employees diurutkan berdasarkan salary DESC.',
        difficulty: 'Medium',
        inputMode: 'text',
        xpReward: 40,
        maxAttempts: 10,
        ordered: true,
        tables: const [employeesTable],
        schemaDdl: 'CREATE TABLE employees (id INT, name TEXT, department TEXT, salary INT, hire_year INT);',
        referenceQuery: 'SELECT name, department, salary FROM employees ORDER BY salary DESC;',
        expectedColumns: const ['name', 'department', 'salary'],
        expectedRows: const [
          ['Eka', 'Data', 16500000],
          ['Budi', 'Data', 15000000],
          ['Citra', 'Engineering', 14500000],
          ['Sari', 'Engineering', 12000000],
          ['Dedi', 'Product', 11000000],
        ],
        hints: const [
          'Pilih kolom name, department, salary dari employees.',
          'Tambahkan ORDER BY salary DESC di akhir query.',
        ],
        explanation: 'ORDER BY salary DESC mengurutkan karyawan dari gaji tertinggi ke terendah.',
      ),

      // 9. Medium - Top 3 Pesanan Terbesar
      SqlChallengeModel(
        id: 'chal-9',
        title: 'Top 3 Transaksi Pesanan Terbesar',
        description: 'Temukan 3 pesanan dengan nominal total_amount tertinggi.',
        storyTheme: 'E-Commerce Quest',
        questContext: 'Misi #9 · Modul ORDER BY & LIMIT',
        objective: 'Tampilkan id dan total_amount dari tabel orders diurutkan berdasarkan total_amount DESC dan dibatasi 3 baris (LIMIT 3).',
        difficulty: 'Medium',
        inputMode: 'text',
        xpReward: 40,
        maxAttempts: 10,
        ordered: true,
        tables: const [ordersTable],
        schemaDdl: 'CREATE TABLE orders (id INT, user_id INT, total_amount INT, status TEXT, order_date TEXT);',
        referenceQuery: 'SELECT id, total_amount FROM orders ORDER BY total_amount DESC LIMIT 3;',
        expectedColumns: const ['id', 'total_amount'],
        expectedRows: const [
          [104, 420000],
          [102, 275000],
          [105, 190000],
        ],
        hints: const [
          'Urutkan dengan ORDER BY total_amount DESC.',
          'Batasi hasil menjadi 3 baris dengan LIMIT 3.',
        ],
        explanation: 'Kombinasi ORDER BY ... DESC LIMIT 3 adalah pola standar untuk mencari Top-3.',
      ),

      // 10. Medium - Filter Karyawan Engineering
      SqlChallengeModel(
        id: 'chal-10',
        title: 'Tim Engineering Senior',
        description: 'Cari anggota tim Engineering dengan gaji di atas 13 juta.',
        storyTheme: 'Enterprise Data Quest',
        questContext: 'Misi #10 · Modul WHERE AND',
        objective: "Tampilkan seluruh kolom (*) dari tabel employees dengan department = 'Engineering' AND salary > 13000000.",
        difficulty: 'Medium',
        inputMode: 'text',
        xpReward: 40,
        maxAttempts: 10,
        tables: const [employeesTable],
        schemaDdl: 'CREATE TABLE employees (id INT, name TEXT, department TEXT, salary INT, hire_year INT);',
        referenceQuery: "SELECT * FROM employees WHERE department = 'Engineering' AND salary > 13000000;",
        expectedColumns: employeesTable.columns,
        expectedRows: const [
          [3, 'Citra', 'Engineering', 14500000, 2021],
        ],
        hints: const [
          "Gunakan WHERE department = 'Engineering' AND salary > 13000000.",
        ],
        explanation: 'Operator AND memastikan kedua syarat departemen dan gaji terpenuhi.',
      ),

      // 11. Medium - Pesanan Selesai di Atas 200 Ribu
      SqlChallengeModel(
        id: 'chal-11',
        title: 'Audit Pesanan Completed Bernilai Tinggi',
        description: 'Tim keuangan membutuhkan daftar pesanan completed di atas Rp200.000.',
        storyTheme: 'E-Commerce Quest',
        questContext: 'Misi #11 · Modul WHERE',
        objective: "Tampilkan id, user_id, dan total_amount dari tabel orders yang berstatus 'completed' AND total_amount > 200000.",
        difficulty: 'Medium',
        inputMode: 'text',
        xpReward: 40,
        maxAttempts: 10,
        tables: const [ordersTable],
        schemaDdl: 'CREATE TABLE orders (id INT, user_id INT, total_amount INT, status TEXT, order_date TEXT);',
        referenceQuery: "SELECT id, user_id, total_amount FROM orders WHERE status = 'completed' AND total_amount > 200000;",
        expectedColumns: const ['id', 'user_id', 'total_amount'],
        expectedRows: const [
          [102, 2, 275000],
          [104, 2, 420000],
        ],
        hints: const [
          "Pilih kolom id, user_id, total_amount dari tabel orders.",
          "Saring dengan WHERE status = 'completed' AND total_amount > 200000.",
        ],
        explanation: 'Menyaring pesanan yang sudah selesai sekaligus bernilai di atas 200.000.',
      ),

      // 12. Medium - Pencarian Pola LIKE
      SqlChallengeModel(
        id: 'chal-12',
        title: 'Pencarian Menu Nasi dengan LIKE',
        description: 'Cari semua hidangan di tabel recipes yang diawali kata Nasi.',
        storyTheme: 'SQL Cooking Quest',
        questContext: 'Misi #12 · Modul LIKE',
        objective: "Tampilkan seluruh kolom (*) dari tabel recipes yang dish_name LIKE 'Nasi%'.",
        difficulty: 'Medium',
        inputMode: 'text',
        xpReward: 40,
        maxAttempts: 10,
        tables: const [recipesTable],
        schemaDdl: 'CREATE TABLE recipes (id INT, dish_name TEXT, category TEXT, prep_minutes INT, calories INT);',
        referenceQuery: "SELECT * FROM recipes WHERE dish_name LIKE 'Nasi%';",
        expectedColumns: recipesTable.columns,
        expectedRows: const [
          [1, 'Nasi Goreng Spesial', 'Main', 20, 520],
        ],
        hints: const [
          "Gunakan operator LIKE 'Nasi%' pada kolom dish_name.",
        ],
        explanation: "Wildcard % pada 'Nasi%' mencocokkan teks apa pun setelah kata Nasi.",
      ),

      // 13. Medium - Urutan Masakan Tercepat
      SqlChallengeModel(
        id: 'chal-13',
        title: 'Urutan Masakan Tercepat ke Terlama',
        description: 'Urutkan hidangan berdasarkan waktu persiapan paling singkat.',
        storyTheme: 'SQL Cooking Quest',
        questContext: 'Misi #13 · Modul ORDER BY ASC',
        objective: 'Tampilkan dish_name dan prep_minutes dari tabel recipes diurutkan berdasarkan prep_minutes ASC.',
        difficulty: 'Medium',
        inputMode: 'text',
        xpReward: 40,
        maxAttempts: 10,
        ordered: true,
        tables: const [recipesTable],
        schemaDdl: 'CREATE TABLE recipes (id INT, dish_name TEXT, category TEXT, prep_minutes INT, calories INT);',
        referenceQuery: 'SELECT dish_name, prep_minutes FROM recipes ORDER BY prep_minutes ASC;',
        expectedColumns: const ['dish_name', 'prep_minutes'],
        expectedRows: const [
          ['Es Cendol Durian', 10],
          ['Gado-Gado Siram', 15],
          ['Nasi Goreng Spesial', 20],
          ['Soto Ayam Lamongan', 35],
          ['Rendang Padang', 120],
        ],
        hints: const ['Gunakan ORDER BY prep_minutes ASC.'],
        explanation: 'ORDER BY prep_minutes ASC mengurutkan dari nilai terkecil ke terbesar.',
      ),

      // 14. Medium - Hitung Pesanan Completed
      SqlChallengeModel(
        id: 'chal-14',
        title: 'Jumlah Transaksi Sukses',
        description: 'Hitung berapa banyak pesanan yang berstatus completed.',
        storyTheme: 'E-Commerce Quest',
        questContext: 'Misi #14 · Modul COUNT & WHERE',
        objective: "Hitung jumlah baris dengan COUNT(*) dari tabel orders yang memiliki status = 'completed'.",
        difficulty: 'Medium',
        inputMode: 'text',
        xpReward: 40,
        maxAttempts: 10,
        tables: const [ordersTable],
        schemaDdl: 'CREATE TABLE orders (id INT, user_id INT, total_amount INT, status TEXT, order_date TEXT);',
        referenceQuery: "SELECT COUNT(*) FROM orders WHERE status = 'completed';",
        expectedColumns: const ['count'],
        expectedRows: const [
          [3],
        ],
        hints: const ["Gunakan SELECT COUNT(*) FROM orders WHERE status = 'completed';"],
        explanation: 'Klausa WHERE dijalankan terlebih dahulu sebelum fungsi agregat COUNT(*).',
      ),

      // 15. Hard - Karyawan Senior Data & Engineering
      SqlChallengeModel(
        id: 'chal-15',
        title: 'Filter Karyawan Senior Lintas Tahun',
        description: 'Temukan karyawan yang direkrut sebelum 2023 dan urutkan gajinya.',
        storyTheme: 'Enterprise Data Quest',
        questContext: 'Misi #15 · Hard Challenge',
        objective: 'Tampilkan name, department, salary dari tabel employees dengan hire_year < 2023 diurutkan berdasarkan salary DESC.',
        difficulty: 'Hard',
        inputMode: 'text',
        xpReward: 80,
        maxAttempts: 8,
        timeLimitSeconds: 900, // 15 menit (Bagian 19)
        ordered: true,
        tables: const [employeesTable],
        schemaDdl: 'CREATE TABLE employees (id INT, name TEXT, department TEXT, salary INT, hire_year INT);',
        referenceQuery: 'SELECT name, department, salary FROM employees WHERE hire_year < 2023 ORDER BY salary DESC;',
        expectedColumns: const ['name', 'department', 'salary'],
        expectedRows: const [
          ['Eka', 'Data', 16500000],
          ['Budi', 'Data', 15000000],
          ['Citra', 'Engineering', 14500000],
        ],
        hints: const [
          'Saring baris dengan WHERE hire_year < 2023.',
          'Urutkan hasil menggunakan ORDER BY salary DESC.',
        ],
        explanation: 'Menggabungkan filter tahun rekrutmen dengan pengurutan gaji menurun.',
      ),

      // 16. Hard - Hidangan Utama Kalori Tinggi
      SqlChallengeModel(
        id: 'chal-16',
        title: 'Hidangan Utama Berenergi Tinggi',
        description: 'Cari hidangan kategori Main dengan kalori di atas 500.',
        storyTheme: 'SQL Cooking Quest',
        questContext: 'Misi #16 · Hard Challenge',
        objective: "Tampilkan dish_name, prep_minutes, calories dari tabel recipes dengan category = 'Main' AND calories > 500 diurutkan berdasarkan calories DESC.",
        difficulty: 'Hard',
        inputMode: 'text',
        xpReward: 80,
        maxAttempts: 8,
        timeLimitSeconds: 900,
        ordered: true,
        tables: const [recipesTable],
        schemaDdl: 'CREATE TABLE recipes (id INT, dish_name TEXT, category TEXT, prep_minutes INT, calories INT);',
        referenceQuery: "SELECT dish_name, prep_minutes, calories FROM recipes WHERE category = 'Main' AND calories > 500 ORDER BY calories DESC;",
        expectedColumns: const ['dish_name', 'prep_minutes', 'calories'],
        expectedRows: const [
          ['Rendang Padang', 120, 650],
          ['Nasi Goreng Spesial', 20, 520],
        ],
        hints: const [
          "Gunakan WHERE category = 'Main' AND calories > 500.",
          'Tambahkan ORDER BY calories DESC.',
        ],
        explanation: 'Menyaring kategori Main dan kalori > 500 lalu mengurutkannya dari tertinggi.',
      ),

      // 17. Hard - Audit Pesanan Non-Cancelled
      SqlChallengeModel(
        id: 'chal-17',
        title: 'Daftar Pesanan Aktif & Selesai',
        description: 'Tampilkan seluruh pesanan yang tidak dibatalkan (status != cancelled).',
        storyTheme: 'E-Commerce Quest',
        questContext: 'Misi #17 · Hard Challenge',
        objective: "Tampilkan id, user_id, total_amount, status dari tabel orders dengan status != 'cancelled' diurutkan berdasarkan id ASC.",
        difficulty: 'Hard',
        inputMode: 'text',
        xpReward: 80,
        maxAttempts: 8,
        timeLimitSeconds: 900,
        ordered: true,
        tables: const [ordersTable],
        schemaDdl: 'CREATE TABLE orders (id INT, user_id INT, total_amount INT, status TEXT, order_date TEXT);',
        referenceQuery: "SELECT id, user_id, total_amount, status FROM orders WHERE status != 'cancelled' ORDER BY id ASC;",
        expectedColumns: const ['id', 'user_id', 'total_amount', 'status'],
        expectedRows: const [
          [101, 1, 150000, 'completed'],
          [102, 2, 275000, 'completed'],
          [103, 3, 85000, 'pending'],
          [104, 2, 420000, 'completed'],
        ],
        hints: const [
          "Gunakan operator != 'cancelled' atau <> 'cancelled'.",
          'Urutkan dengan ORDER BY id ASC.',
        ],
        explanation: 'Operator != mengecualikan baris pesanan yang berstatus cancelled.',
      ),

      // 18. Hard - Top 2 Engineer Termuda
      SqlChallengeModel(
        id: 'chal-18',
        title: 'Engineer Muda Berbakat',
        description: 'Cari engineer di tabel users dan urutkan dari usia termuda.',
        storyTheme: 'Community Quest',
        questContext: 'Misi #18 · Hard Challenge',
        objective: "Tampilkan name, age, city dari tabel users dengan role = 'engineer' diurutkan berdasarkan age ASC.",
        difficulty: 'Hard',
        inputMode: 'text',
        xpReward: 80,
        maxAttempts: 8,
        timeLimitSeconds: 900,
        ordered: true,
        tables: const [usersTable],
        schemaDdl: 'CREATE TABLE users (id INT, name TEXT, age INT, role TEXT, city TEXT);',
        referenceQuery: "SELECT name, age, city FROM users WHERE role = 'engineer' ORDER BY age ASC;",
        expectedColumns: const ['name', 'age', 'city'],
        expectedRows: const [
          ['Kevin', 22, 'Bandung'],
          ['Dimas', 24, 'Yogyakarta'],
        ],
        hints: const ["Gunakan WHERE role = 'engineer' ORDER BY age ASC."],
        explanation: 'Menyaring role engineer dan mengurutkan berdasarkan usia termuda.',
      ),

      // 19. Expert - Analisis Divisi Data Eksekutif
      SqlChallengeModel(
        id: 'chal-19',
        title: 'Analisis Kompensasi Divisi Data',
        description: 'Identifikasi spesialis divisi Data dengan kompensasi tertinggi.',
        storyTheme: 'Enterprise Data Quest',
        questContext: 'Misi #19 · Expert Challenge',
        objective: "Tampilkan id, name, salary, hire_year dari tabel employees dengan department = 'Data' diurutkan berdasarkan salary DESC.",
        difficulty: 'Expert',
        inputMode: 'text',
        xpReward: 150,
        maxAttempts: 5,
        timeLimitSeconds: 1200, // 20 menit (Bagian 19)
        ordered: true,
        strictColumns: true,
        tables: const [employeesTable],
        schemaDdl: 'CREATE TABLE employees (id INT, name TEXT, department TEXT, salary INT, hire_year INT);',
        referenceQuery: "SELECT id, name, salary, hire_year FROM employees WHERE department = 'Data' ORDER BY salary DESC;",
        expectedColumns: const ['id', 'name', 'salary', 'hire_year'],
        expectedRows: const [
          [5, 'Eka', 16500000, 2020],
          [2, 'Budi', 15000000, 2022],
        ],
        hints: const [
          'Perhatikan urutan dan nama kolom karena strict_columns aktif.',
          "Gunakan WHERE department = 'Data' ORDER BY salary DESC.",
        ],
        explanation: 'Pada mode Expert dengan strict_columns, nama dan urutan kolom wajib persis.',
      ),

      // 20. Expert - Optimasi Query Pelanggan Prioritas
      SqlChallengeModel(
        id: 'chal-20',
        title: 'Filter Transaksi Pelanggan VIP #2',
        description: 'Temukan seluruh riwayat pesanan milik user_id = 2 diurutkan dari nominal tertinggi.',
        storyTheme: 'E-Commerce Quest',
        questContext: 'Misi #20 · Expert Challenge',
        objective: 'Tampilkan id, total_amount, order_date dari tabel orders dengan user_id = 2 diurutkan berdasarkan total_amount DESC.',
        difficulty: 'Expert',
        inputMode: 'text',
        xpReward: 150,
        maxAttempts: 5,
        timeLimitSeconds: 1200,
        ordered: true,
        strictColumns: true,
        tables: const [ordersTable],
        schemaDdl: 'CREATE TABLE orders (id INT, user_id INT, total_amount INT, status TEXT, order_date TEXT);',
        referenceQuery: 'SELECT id, total_amount, order_date FROM orders WHERE user_id = 2 ORDER BY total_amount DESC;',
        expectedColumns: const ['id', 'total_amount', 'order_date'],
        expectedRows: const [
          [104, 420000, '2026-10-05'],
          [102, 275000, '2026-10-02'],
        ],
        hints: const [
          'Pilih kolom id, total_amount, order_date dari tabel orders.',
          'Gunakan WHERE user_id = 2 ORDER BY total_amount DESC.',
        ],
        explanation: 'Menyaring pesanan pelanggan VIP user_id = 2 secara terurut menurun.',
      ),
    ];
  }

  /// Bagian 20: 3 Misi Harian per pengguna (1 Mudah, 1 Sedang, 1 Bebas)
  static List<DailyMissionModel> buildInitialMissions() {
    final now = DateTime.now();
    final midnightNext = DateTime(now.year, now.month, now.day + 1);
    return [
      DailyMissionModel(
        id: 'mis-1',
        title: 'Selesaikan 1 Lesson SQL',
        description: 'Baca materi, jalankan latihan query, dan lulus kuis pada 1 lesson.',
        requirementType: 'lesson_completed',
        target: 1,
        progress: 0,
        xpReward: 30,
        difficulty: 'Mudah',
        status: 'available',
        expiresAt: midnightNext,
      ),
      DailyMissionModel(
        id: 'mis-2',
        title: 'Menangkan 2 SQL Challenge',
        description: 'Kirim jawaban benar pada 2 tantangan di SQL Game.',
        requirementType: 'challenges_completed',
        target: 2,
        progress: 1,
        xpReward: 50,
        difficulty: 'Sedang',
        status: 'in_progress',
        expiresAt: midnightNext,
      ),
      DailyMissionModel(
        id: 'mis-3',
        title: 'Kumpulkan 100 XP Hari Ini',
        description: 'Raih minimal 100 XP dari lesson, kuis, atau challenge.',
        requirementType: 'xp_earned',
        target: 100,
        progress: 60,
        xpReward: 40,
        difficulty: 'Bebas',
        status: 'in_progress',
        expiresAt: midnightNext,
      ),
    ];
  }

  /// Bagian 23 & 37: 3 Achievement MVP (First Lesson, First SQL Query, First Game) + daftar lengkap
  static List<AchievementModel> buildInitialAchievements() {
    return [
      AchievementModel(
        id: 'ach-1',
        code: 'first_lesson',
        name: 'First Lesson',
        description: 'Menyelesaikan 1 lesson pertama di Learning Path.',
        iconName: 'menu_book',
        xpReward: 10,
        isUnlocked: true,
        unlockedAt: DateTime(2026, 10, 25),
        isMvp: true,
      ),
      AchievementModel(
        id: 'ach-2',
        code: 'first_sql_query',
        name: 'First SQL Query',
        description: 'Menjalankan 1 eksekusi query berhasil di SQL Sandbox.',
        iconName: 'terminal',
        xpReward: 10,
        isUnlocked: true,
        unlockedAt: DateTime(2026, 10, 25),
        isMvp: true,
      ),
      AchievementModel(
        id: 'ach-3',
        code: 'first_game',
        name: 'First Game',
        description: 'Menyelesaikan 1 SQL Challenge dengan hasil benar.',
        iconName: 'sports_esports',
        xpReward: 20,
        isUnlocked: true,
        unlockedAt: DateTime(2026, 10, 26),
        isMvp: true,
      ),
      const AchievementModel(
        id: 'ach-4',
        code: 'sql_beginner',
        name: 'SQL Beginner',
        description: 'Menamatkan seluruh modul pada Path SQL Beginner.',
        iconName: 'workspace_premium',
        xpReward: 100,
        isUnlocked: false,
        isMvp: false,
      ),
      const AchievementModel(
        id: 'ach-5',
        code: 'streak_7',
        name: '7 Day Streak',
        description: 'Belajar konsisten selama 7 hari berturut-turut.',
        iconName: 'local_fire_department',
        xpReward: 50,
        isUnlocked: false,
        isMvp: false,
      ),
      const AchievementModel(
        id: 'ach-6',
        code: 'perfect_score',
        name: 'Perfect Score',
        description: 'Menyelesaikan Challenge Hard/Expert pada percobaan pertama tanpa hint.',
        iconName: 'military_tech',
        xpReward: 50,
        isUnlocked: false,
        isMvp: false,
      ),
      const AchievementModel(
        id: 'ach-7',
        code: 'sql_master',
        name: 'SQL Master',
        description: 'Mencapai Level 10 (SQL Master).',
        iconName: 'emoji_events',
        xpReward: 500,
        isUnlocked: false,
        isMvp: false,
      ),
    ];
  }

  /// Bagian 24 & AC-13: Leaderboard Top 50 + posisi pengguna
  static List<LeaderboardEntryModel> buildLeaderboard({
    required UserProfileModel currentUser,
    required String periodType, // global, weekly, monthly
  }) {
    final factor = periodType == 'weekly'
        ? 0.25
        : periodType == 'monthly'
            ? 0.6
            : 1.0;

    final names = [
      ('dimas_se', 'Dimas Pratama', 2450, 2),
      ('budi_data', 'Budi Santoso', 2180, 1),
      ('sari_dev', 'Sari Kusuma', 1940, -1),
      ('nadia_sql', 'Nadia Putri', 1760, 3),
      ('farhan_pg', 'Farhan Akbar', 1620, 0),
      ('citra_db', 'Citra Lestari', 1490, 2),
      ('reza_query', 'Reza Mahendra', 1350, -2),
      ('putri_analytics', 'Putri Maharani', 1210, 1),
      ('andi_backend', 'Andi Wijaya', 1100, 0),
      ('bagas_code', 'Bagas Saputra', 980, 4),
      ('tiara_tech', 'Tiara Anindya', 910, -1),
    ];

    final entries = <LeaderboardEntryModel>[];
    for (int i = 0; i < 50; i++) {
      if (i < names.length) {
        final item = names[i];
        final xp = (item.$3 * factor).round();
        entries.add(
          LeaderboardEntryModel(
            rank: i + 1,
            userId: 'user_${i + 1}',
            username: item.$1,
            fullName: item.$2,
            level: (xp ~/ 250).clamp(1, 10),
            xp: xp,
            rankChange: item.$4,
          ),
        );
      } else {
        final rawXp = (890 - (i - names.length) * 18).clamp(40, 900);
        final xp = (rawXp * factor).round();
        entries.add(
          LeaderboardEntryModel(
            rank: i + 1,
            userId: 'user_${i + 1}',
            username: 'learner_${i + 1}',
            fullName: 'SQL Learner #${i + 1}',
            level: (xp ~/ 250).clamp(1, 10),
            xp: xp,
            rankChange: (i % 3) - 1,
          ),
        );
      }
    }

    // Insert or replace current user based on XP
    final myXp = (currentUser.totalXp * factor).round();
    entries.removeWhere((e) => e.username == currentUser.username);
    entries.add(
      LeaderboardEntryModel(
        rank: 0,
        userId: currentUser.id,
        username: currentUser.username,
        fullName: currentUser.fullName,
        level: currentUser.level,
        xp: myXp,
        rankChange: 2,
        isCurrentUser: true,
      ),
    );

    entries.sort((a, b) => b.xp.compareTo(a.xp));
    return List.generate(entries.length, ( idx) {
      final e = entries[idx];
      return LeaderboardEntryModel(
        rank: idx + 1,
        userId: e.userId,
        username: e.username,
        fullName: e.fullName,
        level: e.level,
        xp: e.xp,
        rankChange: e.rankChange,
        isCurrentUser: e.isCurrentUser,
      );
    });
  }

  static List<AppNotificationModel> buildInitialNotifications() {
    final now = DateTime.now();
    return [
      AppNotificationModel(
        id: 'notif-1',
        type: 'achievement_unlocked',
        title: 'Achievement Terbuka: First Game!',
        body: 'Selamat! Kamu berhasil menyelesaikan SQL Challenge pertamamu (+20 XP).',
        createdAt: now.subtract(const Duration(hours: 2)),
        isRead: false,
        deepLink: '/achievements',
      ),
      AppNotificationModel(
        id: 'notif-2',
        type: 'level_up',
        title: 'Naik ke Level 4 — SQL Practitioner!',
        body: 'Total XP kamu menembus 600 XP. Terus pertahankan streak belajarmu!',
        createdAt: now.subtract(const Duration(days: 1)),
        isRead: false,
        deepLink: '/profile',
      ),
      AppNotificationModel(
        id: 'notif-3',
        type: 'daily_mission',
        title: '3 Misi Harian Baru Tersedia',
        body: 'Selesaikan ketiga misi hari ini untuk klaim bonus ekstra +30 XP.',
        createdAt: now.subtract(const Duration(hours: 5)),
        isRead: true,
        deepLink: '/missions',
      ),
    ];
  }
}

