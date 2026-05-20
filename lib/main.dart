import 'package:flutter/material.dart';

void main() {
  runApp(const LibraryApp());
}

enum Genre { fantasy, detective, science, romance, history }

extension GenreExtension on Genre {
  String get displayName {
    switch (this) {
      case Genre.fantasy:
        return 'Фэнтези';
      case Genre.detective:
        return 'Детектив';
      case Genre.science:
        return 'Наука';
      case Genre.romance:
        return 'Романтика';
      case Genre.history:
        return 'История';
    }
  }
}

class Book {
  String title;
  String author;
  int year;
  String imageUrl;
  Genre genre;
  bool isLiked;

  Book({
    required this.title,
    required this.author,
    required this.year,
    required this.imageUrl,
    required this.genre,
    this.isLiked = false,
  });

  void toggleLike() {
    isLiked = !isLiked;
  }
}

Future<List<Book>> loadBooks() async {
  await Future.delayed(const Duration(seconds: 1));

  return [
    Book(
      title: 'Гарри Поттер',
      author: 'Дж. К. Роулинг',
      year: 1997,
      imageUrl:
      'https://avatars.mds.yandex.net/get-mpic/4490717/img_id8014888491641271656.jpeg/optimize',
      genre: Genre.fantasy,
    ),
    Book(
      title: 'Шерлок Холмс',
      author: 'Артур Конан Дойл',
      year: 1892,
      imageUrl:
      'https://avatars.mds.yandex.net/get-mpic/4944925/2a000001948e98914321c11ce2706be50ca1/optimize',
      genre: Genre.detective,
    ),
    Book(
      title: 'Краткая история времени',
      author: 'Стивен Хокинг',
      year: 1988,
      imageUrl:
      'https://avatars.mds.yandex.net/get-mpic/4544730/img_id5093649371981373274.jpeg/optimize',
      genre: Genre.science,
    ),
    Book(
      title: 'Гордость и предубеждение',
      author: 'Джейн Остин',
      year: 1813,
      imageUrl:
      'https://main-cdn.sbermegamarket.ru/big2/hlr-system/153/562/398/510/311/020/100023055575b0.jpg',
      genre: Genre.romance,
    ),
    Book(
      title: 'История Древнего мира',
      author: 'Александр Немировский',
      year: 1970,
      imageUrl:
      'https://basket-12.wbbasket.ru/vol1683/part168363/168363643/images/big/1.webp',
      genre: Genre.history,
    ),
  ];
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Библиотека книг',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const LibraryScreen(),
    );
  }
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  List<Book> books = [];
  Genre? selectedGenre;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getBooks();
  }

  Future<void> getBooks() async {
    List<Book> loadedBooks = await loadBooks();

    setState(() {
      books = loadedBooks;
      isLoading = false;
    });
  }

  List<Book> get filteredBooks {
    if (selectedGenre == null) {
      return books;
    }

    return books.where((book) => book.genre == selectedGenre).toList();
  }

  void toggleLike(Book book) {
    setState(() {
      book.toggleLike();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          book.isLiked
              ? 'Книга "${book.title}" добавлена в избранное'
              : 'Книга "${book.title}" удалена из избранного',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void openBookDetails(Book book) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(book.title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 180,
                child: Image.network(
                  book.imageUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.image_not_supported,
                      size: 60,
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text('Автор: ${book.author}'),
              Text('Год выпуска: ${book.year}'),
              Text('Жанр: ${book.genre.displayName}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Закрыть'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Библиотека книг'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<Genre?>(
              initialValue: selectedGenre,
              decoration: const InputDecoration(
                labelText: 'Фильтр по жанру',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<Genre?>(
                  value: null,
                  child: Text('Все жанры'),
                ),
                ...Genre.values.map(
                      (genre) => DropdownMenuItem<Genre?>(
                    value: genre,
                    child: Text(genre.displayName),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  selectedGenre = value;
                });
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredBooks.length,
              itemBuilder: (context, index) {
                Book book = filteredBooks[index];

                return GestureDetector(
                  onTap: () => openBookDetails(book),
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            onPressed: () => toggleLike(book),
                            icon: Icon(
                              book.isLiked
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: book.isLiked
                                  ? Colors.red
                                  : Colors.grey,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 140,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Image.network(
                              book.imageUrl,
                              fit: BoxFit.contain,
                              errorBuilder:
                                  (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey.shade300,
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    size: 40,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            book.title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}