import React, { useMemo, useState } from 'react';
import { ArrowLeft, Book, BookOpen, ChevronLeft, ChevronRight, Search, Trophy } from 'lucide-react';
import { OFFLINE_BOOKS, type OfflineBook } from '../../data/practiceContent';
import { saveLocalTestResult, type TestResultMetrics } from '../../utils/localProgress';
import TypingTestComponent from './TypingTestComponent';

interface BookProgress {
  completedChapters: number[];
  totalWordsTyped: number;
  bestWpm: number;
  lastUpdated: string;
}

type BookProgressMap = Record<string, BookProgress>;
type SearchType = 'title' | 'author' | 'subject';

const PROGRESS_KEY = 'bookTypingProgressMap';

const searchTypeLabels: Record<SearchType, string> = {
  title: 'Tiêu đề',
  author: 'Tác giả',
  subject: 'Chủ đề',
};

const loadProgressMap = (): BookProgressMap => {
  try {
    const raw = localStorage.getItem(PROGRESS_KEY);
    if (!raw) return {};
    const parsed = JSON.parse(raw);
    return parsed && typeof parsed === 'object' ? parsed : {};
  } catch (error) {
    console.error('Failed to load book progress:', error);
    return {};
  }
};

const countWords = (text: string) => text.trim().split(/\s+/).filter(Boolean).length;

const BookPracticeComponent: React.FC = () => {
  const [selectedBook, setSelectedBook] = useState<OfflineBook | null>(null);
  const [selectedChapterIndex, setSelectedChapterIndex] = useState(0);
  const [searchQuery, setSearchQuery] = useState('');
  const [searchType, setSearchType] = useState<SearchType>('title');
  const [progressMap, setProgressMap] = useState<BookProgressMap>(() => loadProgressMap());

  const filteredBooks = useMemo(() => {
    const query = searchQuery.trim().toLowerCase();
    if (!query) return OFFLINE_BOOKS;

    return OFFLINE_BOOKS.filter((book) => {
      if (searchType === 'title') return book.title.toLowerCase().includes(query);
      if (searchType === 'author') return book.author.toLowerCase().includes(query);
      return book.subjects.some((subject) => subject.toLowerCase().includes(query));
    });
  }, [searchQuery, searchType]);

  const selectedChapter = selectedBook?.chapters[selectedChapterIndex] || null;
  const selectedProgress = selectedBook ? progressMap[selectedBook.id] : undefined;
  const completedChapters = selectedProgress?.completedChapters || [];
  const progressPercent = selectedBook
    ? Math.round((completedChapters.length / selectedBook.chapters.length) * 100)
    : 0;

  const selectBook = (book: OfflineBook) => {
    setSelectedBook(book);
    setSelectedChapterIndex(0);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const updateProgress = (results: TestResultMetrics) => {
    if (!selectedBook || !selectedChapter) return;

    saveLocalTestResult({
      source: 'book',
      testType: 'book',
      difficulty: 'intermediate',
      duration: 300,
      textContent: selectedChapter.content,
      bookTitle: selectedBook.title,
      chapterTitle: selectedChapter.title,
      ...results,
    });

    setProgressMap((current) => {
      const existing = current[selectedBook.id] || {
        completedChapters: [],
        totalWordsTyped: 0,
        bestWpm: 0,
        lastUpdated: new Date().toISOString(),
      };

      const completed = Array.from(new Set([...existing.completedChapters, selectedChapterIndex])).sort((a, b) => a - b);
      const nextProgress: BookProgress = {
        completedChapters: completed,
        totalWordsTyped: existing.totalWordsTyped + results.wordsTyped,
        bestWpm: Math.max(existing.bestWpm, results.wpm),
        lastUpdated: new Date().toISOString(),
      };
      const nextMap = { ...current, [selectedBook.id]: nextProgress };
      localStorage.setItem(PROGRESS_KEY, JSON.stringify(nextMap));
      return nextMap;
    });
  };

  const goToChapter = (chapterIndex: number) => {
    if (!selectedBook) return;
    const safeIndex = Math.max(0, Math.min(chapterIndex, selectedBook.chapters.length - 1));
    setSelectedChapterIndex(safeIndex);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  return (
    <div className="mx-auto max-w-6xl">
      <div className="mb-8">
        <h1 className="mb-2 text-3xl font-bold text-gray-900 dark:text-white">Luyện gõ phím với sách</h1>
        <p className="text-gray-600 dark:text-gray-400">
          Thư viện offline với nội dung đã chọn sẵn, có tiến độ theo chương và lưu kết quả vào bảng điều khiển.
        </p>
      </div>

      {!selectedBook && (
        <>
          <div className="mb-6 rounded-lg border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-700 dark:bg-gray-800">
            <h2 className="mb-4 text-xl font-semibold text-gray-900 dark:text-white">Tìm sách trong thư viện</h2>

            <div className="flex flex-col gap-4 sm:flex-row">
              <select
                value={searchType}
                onChange={(event) => setSearchType(event.target.value as SearchType)}
                aria-label="Chọn loại tìm kiếm"
                className="input sm:w-36"
              >
                {(Object.keys(searchTypeLabels) as SearchType[]).map((type) => (
                  <option key={type} value={type}>
                    {searchTypeLabels[type]}
                  </option>
                ))}
              </select>

              <div className="flex flex-1 gap-2">
                <input
                  type="text"
                  value={searchQuery}
                  onChange={(event) => setSearchQuery(event.target.value)}
                  placeholder={`Tìm theo ${searchTypeLabels[searchType].toLowerCase()}...`}
                  className="input flex-1"
                />
                <div className="flex h-10 w-10 items-center justify-center rounded-md bg-blue-600 text-white" aria-hidden="true">
                  <Search className="h-4 w-4" />
                </div>
              </div>
            </div>
          </div>

          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
            {filteredBooks.map((book) => {
              const progress = progressMap[book.id];
              const completed = progress?.completedChapters.length || 0;
              const percent = Math.round((completed / book.chapters.length) * 100);

              return (
                <article
                  key={book.id}
                  className="rounded-lg border border-gray-200 bg-white p-5 shadow-sm dark:border-gray-700 dark:bg-gray-800"
                >
                  <div className="mb-4 flex items-start gap-3">
                    <div className="rounded-lg bg-blue-50 p-2 text-blue-600 dark:bg-blue-900/30 dark:text-blue-300">
                      <Book className="h-5 w-5" />
                    </div>
                    <div className="min-w-0 flex-1">
                      <h3 className="text-lg font-semibold text-gray-900 dark:text-white">{book.title}</h3>
                      <p className="text-sm text-gray-600 dark:text-gray-400">Tác giả {book.author}</p>
                    </div>
                  </div>

                  <p className="mb-4 text-sm leading-6 text-gray-600 dark:text-gray-400">{book.description}</p>

                  <div className="mb-4 flex flex-wrap gap-2">
                    {book.subjects.map((subject) => (
                      <span
                        key={subject}
                        className="rounded bg-blue-50 px-2 py-1 text-xs font-medium text-blue-700 dark:bg-blue-900/30 dark:text-blue-300"
                      >
                        {subject}
                      </span>
                    ))}
                  </div>

                  <div className="mb-4">
                    <div className="mb-1 flex justify-between text-xs text-gray-500 dark:text-gray-400">
                      <span>{completed}/{book.chapters.length} chương hoàn thành</span>
                      <span>{percent}%</span>
                    </div>
                    <div className="h-2 rounded-full bg-gray-100 dark:bg-gray-700">
                      <div className="h-2 rounded-full bg-blue-600" style={{ width: `${percent}%` }} />
                    </div>
                  </div>

                  <button onClick={() => selectBook(book)} className="btn btn-primary w-full py-2">
                    <BookOpen className="mr-2 h-4 w-4" />
                    Bắt đầu luyện sách
                  </button>
                </article>
              );
            })}
          </div>

          {!filteredBooks.length && (
            <div className="rounded-lg border border-gray-200 bg-white p-10 text-center text-gray-500 dark:border-gray-700 dark:bg-gray-800 dark:text-gray-400">
              Không tìm thấy sách phù hợp trong thư viện offline.
            </div>
          )}
        </>
      )}

      {selectedBook && selectedChapter && (
        <div className="space-y-6">
          <div className="rounded-lg border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-700 dark:bg-gray-800">
            <button
              onClick={() => setSelectedBook(null)}
              className="btn btn-outline mb-5 px-3 py-2"
            >
              <ArrowLeft className="mr-2 h-4 w-4" />
              Quay lại thư viện
            </button>

            <div className="flex flex-col gap-4 lg:flex-row lg:items-start lg:justify-between">
              <div>
                <h2 className="text-2xl font-bold text-gray-900 dark:text-white">{selectedBook.title}</h2>
                <p className="mt-1 text-gray-600 dark:text-gray-400">Tác giả {selectedBook.author}</p>
                <p className="mt-3 max-w-2xl text-sm leading-6 text-gray-600 dark:text-gray-400">
                  Chương hiện tại: <span className="font-medium text-gray-900 dark:text-white">{selectedChapter.title}</span>
                </p>
              </div>

              <div className="grid grid-cols-3 gap-3 text-center sm:min-w-[22rem]">
                <div className="rounded-lg bg-blue-50 p-3 dark:bg-blue-900/20">
                  <div className="text-xl font-bold text-blue-700 dark:text-blue-300">{selectedChapterIndex + 1}/{selectedBook.chapters.length}</div>
                  <div className="text-xs text-gray-600 dark:text-gray-400">Chương</div>
                </div>
                <div className="rounded-lg bg-green-50 p-3 dark:bg-green-900/20">
                  <div className="text-xl font-bold text-green-700 dark:text-green-300">{progressPercent}%</div>
                  <div className="text-xs text-gray-600 dark:text-gray-400">Tiến độ</div>
                </div>
                <div className="rounded-lg bg-yellow-50 p-3 dark:bg-yellow-900/20">
                  <div className="flex items-center justify-center text-xl font-bold text-yellow-700 dark:text-yellow-300">
                    <Trophy className="mr-1 h-4 w-4" />
                    {selectedProgress?.bestWpm || 0}
                  </div>
                  <div className="text-xs text-gray-600 dark:text-gray-400">WPM tốt nhất</div>
                </div>
              </div>
            </div>
          </div>

          <div className="rounded-lg border border-gray-200 bg-white p-4 shadow-sm dark:border-gray-700 dark:bg-gray-800">
            <div className="flex flex-col gap-3 md:flex-row md:items-center md:justify-between">
              <button
                onClick={() => goToChapter(selectedChapterIndex - 1)}
                disabled={selectedChapterIndex === 0}
                className="btn btn-outline px-3 py-2 disabled:cursor-not-allowed"
              >
                <ChevronLeft className="mr-2 h-4 w-4" />
                Chương trước
              </button>

              <select
                value={selectedChapterIndex}
                onChange={(event) => goToChapter(Number(event.target.value))}
                className="input md:max-w-md"
                aria-label="Chọn chương luyện tập"
              >
                {selectedBook.chapters.map((chapter, index) => (
                  <option key={chapter.title} value={index}>
                    {index + 1}. {chapter.title} ({countWords(chapter.content)} từ)
                  </option>
                ))}
              </select>

              <button
                onClick={() => goToChapter(selectedChapterIndex + 1)}
                disabled={selectedChapterIndex === selectedBook.chapters.length - 1}
                className="btn btn-outline px-3 py-2 disabled:cursor-not-allowed"
              >
                Chương sau
                <ChevronRight className="ml-2 h-4 w-4" />
              </button>
            </div>
          </div>

          <TypingTestComponent
            key={`${selectedBook.id}-${selectedChapterIndex}`}
            text={selectedChapter.content}
            duration={300}
            onComplete={updateProgress}
          />
        </div>
      )}
    </div>
  );
};

export default BookPracticeComponent;
