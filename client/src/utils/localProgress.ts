import type { Difficulty, TestType } from '../data/practiceContent';

const HISTORY_KEY = 'testHistory';

export interface TestResultMetrics {
  wpm: number;
  accuracy: number;
  errors: number;
  consistency: number;
  wordsTyped: number;
  timeSpent: number;
}

export interface StoredTestResult extends TestResultMetrics {
  id: string;
  source: 'test' | 'book';
  testType: TestType | 'book';
  difficulty: Difficulty;
  duration: number;
  textContent?: string;
  bookTitle?: string;
  chapterTitle?: string;
  date: string;
}

export interface LocalStats {
  totalTests: number;
  bestWpm: number;
  avgWpm: number;
  avgAccuracy: number;
  totalTimeTyped: number;
  streakDays: number;
  wordsTyped: number;
}

export const loadLocalTestHistory = (): StoredTestResult[] => {
  try {
    const rawHistory = localStorage.getItem(HISTORY_KEY);
    if (!rawHistory) return [];

    const parsed = JSON.parse(rawHistory);
    if (!Array.isArray(parsed)) return [];

    return parsed
      .filter((item): item is StoredTestResult => Boolean(item && typeof item === 'object'))
      .map((item) => ({
        id: String(item.id || Date.now()),
        source: item.source === 'book' ? 'book' : 'test',
        testType: item.testType || 'sentences',
        difficulty: item.difficulty || 'intermediate',
        duration: Number(item.duration) || Number(item.timeSpent) || 60,
        textContent: item.textContent,
        bookTitle: item.bookTitle,
        chapterTitle: item.chapterTitle,
        date: item.date || new Date().toISOString(),
        wpm: Number(item.wpm) || 0,
        accuracy: Number(item.accuracy) || 0,
        errors: Number(item.errors) || 0,
        consistency: Number(item.consistency) || 0,
        wordsTyped: Number(item.wordsTyped) || 0,
        timeSpent: Number(item.timeSpent) || Number(item.duration) || 0,
      }));
  } catch (error) {
    console.error('Failed to read local test history:', error);
    return [];
  }
};

export const saveLocalTestResult = (result: Omit<StoredTestResult, 'id' | 'date'>): StoredTestResult => {
  const record: StoredTestResult = {
    id: `${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
    date: new Date().toISOString(),
    ...result,
  };

  const history = loadLocalTestHistory();
  history.push(record);

  const trimmedHistory = history.slice(-100);
  localStorage.setItem(HISTORY_KEY, JSON.stringify(trimmedHistory));

  return record;
};

export const getLocalStats = (history = loadLocalTestHistory()): LocalStats => {
  if (!history.length) {
    return {
      totalTests: 0,
      bestWpm: 0,
      avgWpm: 0,
      avgAccuracy: 0,
      totalTimeTyped: 0,
      streakDays: 0,
      wordsTyped: 0,
    };
  }

  const totalTests = history.length;
  const bestWpm = Math.max(...history.map((item) => item.wpm));
  const avgWpm = history.reduce((sum, item) => sum + item.wpm, 0) / totalTests;
  const avgAccuracy = history.reduce((sum, item) => sum + item.accuracy, 0) / totalTests;
  const totalTimeTyped = history.reduce((sum, item) => sum + (item.timeSpent || item.duration || 0), 0);
  const wordsTyped = history.reduce((sum, item) => sum + item.wordsTyped, 0);
  const streakDays = calculateStreakDays(history);

  return {
    totalTests,
    bestWpm: Math.round(bestWpm),
    avgWpm: Math.round(avgWpm),
    avgAccuracy: Math.round(avgAccuracy),
    totalTimeTyped: Math.round(totalTimeTyped),
    streakDays,
    wordsTyped,
  };
};

export const filterHistoryByPeriod = (
  history: StoredTestResult[],
  period: 'all' | 'today' | 'week' | 'month',
): StoredTestResult[] => {
  if (period === 'all') return history;

  const now = new Date();
  const startDate = new Date(now);

  if (period === 'today') {
    startDate.setHours(0, 0, 0, 0);
  }

  if (period === 'week') {
    startDate.setDate(now.getDate() - 7);
  }

  if (period === 'month') {
    startDate.setMonth(now.getMonth() - 1);
  }

  return history.filter((item) => {
    const itemDate = new Date(item.date);
    return !Number.isNaN(itemDate.getTime()) && itemDate >= startDate;
  });
};

const calculateStreakDays = (history: StoredTestResult[]): number => {
  const days = new Set(
    history
      .map((item) => new Date(item.date))
      .filter((date) => !Number.isNaN(date.getTime()))
      .map((date) => date.toDateString()),
  );

  let streak = 0;
  const cursor = new Date();

  while (days.has(cursor.toDateString())) {
    streak += 1;
    cursor.setDate(cursor.getDate() - 1);
  }

  return streak;
};
