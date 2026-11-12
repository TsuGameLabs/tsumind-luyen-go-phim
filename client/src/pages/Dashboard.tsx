import React, { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { ArrowRight, BarChart3, BookOpen, Clock, Target, Trophy, Zap } from 'lucide-react';
import { getLocalStats, loadLocalTestHistory, type LocalStats, type StoredTestResult } from '../utils/localProgress';

const Dashboard: React.FC = () => {
  const [history, setHistory] = useState<StoredTestResult[]>([]);
  const [stats, setStats] = useState<LocalStats>(() => getLocalStats());

  const refreshData = () => {
    const nextHistory = loadLocalTestHistory();
    setHistory(nextHistory);
    setStats(getLocalStats(nextHistory));
  };

  useEffect(() => {
    refreshData();
    window.addEventListener('focus', refreshData);
    window.addEventListener('storage', refreshData);
    return () => {
      window.removeEventListener('focus', refreshData);
      window.removeEventListener('storage', refreshData);
    };
  }, []);

  const recentSessions = useMemo(() => {
    return [...history]
      .sort((a, b) => new Date(b.date).getTime() - new Date(a.date).getTime())
      .slice(0, 5);
  }, [history]);

  const formatTime = (seconds: number) => {
    const hours = Math.floor(seconds / 3600);
    const minutes = Math.floor((seconds % 3600) / 60);
    if (hours > 0) return `${hours}h ${minutes}m`;
    if (minutes > 0) return `${minutes}m`;
    return `${seconds}s`;
  };

  const formatDate = (value: string) => {
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return 'Không rõ thời gian';
    return date.toLocaleString('vi-VN', {
      day: '2-digit',
      month: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
    });
  };

  const sessionLabel = (session: StoredTestResult) => {
    if (session.source === 'book') return session.bookTitle || 'Luyện sách';
    return 'Kiểm tra tốc độ';
  };

  return (
    <div className="mx-auto max-w-7xl">
      <div className="mb-8">
        <h1 className="mb-2 text-3xl font-bold text-gray-900 dark:text-white">Bảng điều khiển gõ phím</h1>
        <p className="text-gray-600 dark:text-gray-400">
          Tổng hợp kết quả từ kiểm tra tốc độ và luyện sách, lưu cục bộ trên thiết bị này.
        </p>
      </div>

      {stats.totalTests === 0 ? (
        <div className="py-12 text-center">
          <div className="mx-auto mb-6 flex h-24 w-24 items-center justify-center rounded-full bg-blue-100 dark:bg-blue-900/30">
            <Trophy className="h-12 w-12 text-blue-600 dark:text-blue-400" />
          </div>
          <h2 className="mb-2 text-2xl font-bold text-gray-900 dark:text-white">Chưa có phiên luyện tập</h2>
          <p className="mx-auto mb-6 max-w-md text-gray-600 dark:text-gray-400">
            Hãy hoàn thành một bài kiểm tra hoặc một chương sách để dashboard bắt đầu hiển thị tiến bộ của bạn.
          </p>

          <div className="mx-auto grid max-w-md grid-cols-1 gap-3 sm:grid-cols-2">
            <Link to="/test" className="flex items-center justify-between rounded-lg bg-blue-600 p-4 font-medium text-white transition-colors hover:bg-blue-700">
              Kiểm tra tốc độ
              <ArrowRight className="h-4 w-4" />
            </Link>
            <Link to="/books" className="flex items-center justify-between rounded-lg bg-green-600 p-4 font-medium text-white transition-colors hover:bg-green-700">
              Luyện với sách
              <ArrowRight className="h-4 w-4" />
            </Link>
          </div>
        </div>
      ) : (
        <>
          <div className="mb-8 grid grid-cols-1 gap-5 md:grid-cols-2 lg:grid-cols-4">
            <div className="rounded-lg border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-700 dark:bg-gray-800">
              <div className="flex items-center">
                <div className="rounded-lg bg-blue-100 p-2 dark:bg-blue-900/30">
                  <Zap className="h-6 w-6 text-blue-600 dark:text-blue-400" />
                </div>
                <div className="ml-4">
                  <p className="text-sm font-medium text-gray-600 dark:text-gray-400">WPM cao nhất</p>
                  <p className="text-2xl font-bold text-gray-900 dark:text-white">{stats.bestWpm}</p>
                </div>
              </div>
            </div>

            <div className="rounded-lg border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-700 dark:bg-gray-800">
              <div className="flex items-center">
                <div className="rounded-lg bg-green-100 p-2 dark:bg-green-900/30">
                  <Target className="h-6 w-6 text-green-600 dark:text-green-400" />
                </div>
                <div className="ml-4">
                  <p className="text-sm font-medium text-gray-600 dark:text-gray-400">Độ chính xác TB</p>
                  <p className="text-2xl font-bold text-gray-900 dark:text-white">{stats.avgAccuracy}%</p>
                </div>
              </div>
            </div>

            <div className="rounded-lg border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-700 dark:bg-gray-800">
              <div className="flex items-center">
                <div className="rounded-lg bg-purple-100 p-2 dark:bg-purple-900/30">
                  <BarChart3 className="h-6 w-6 text-purple-600 dark:text-purple-400" />
                </div>
                <div className="ml-4">
                  <p className="text-sm font-medium text-gray-600 dark:text-gray-400">Phiên đã lưu</p>
                  <p className="text-2xl font-bold text-gray-900 dark:text-white">{stats.totalTests}</p>
                </div>
              </div>
            </div>

            <div className="rounded-lg border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-700 dark:bg-gray-800">
              <div className="flex items-center">
                <div className="rounded-lg bg-orange-100 p-2 dark:bg-orange-900/30">
                  <Clock className="h-6 w-6 text-orange-600 dark:text-orange-400" />
                </div>
                <div className="ml-4">
                  <p className="text-sm font-medium text-gray-600 dark:text-gray-400">Thời gian luyện</p>
                  <p className="text-2xl font-bold text-gray-900 dark:text-white">{formatTime(stats.totalTimeTyped)}</p>
                </div>
              </div>
            </div>
          </div>

          <div className="grid grid-cols-1 gap-6 lg:grid-cols-3">
            <div className="rounded-lg border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-700 dark:bg-gray-800">
              <h2 className="mb-4 text-lg font-semibold text-gray-900 dark:text-white">Thống kê nhanh</h2>
              <div className="space-y-4">
                <div className="flex items-center justify-between">
                  <span className="text-gray-600 dark:text-gray-400">WPM trung bình</span>
                  <span className="font-medium text-gray-900 dark:text-white">{stats.avgWpm}</span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-gray-600 dark:text-gray-400">Số từ đã gõ</span>
                  <span className="font-medium text-gray-900 dark:text-white">{stats.wordsTyped.toLocaleString('vi-VN')}</span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-gray-600 dark:text-gray-400">Chuỗi luyện tập</span>
                  <span className="font-medium text-gray-900 dark:text-white">{stats.streakDays} ngày</span>
                </div>
              </div>

              <div className="mt-6 grid gap-2">
                <Link to="/test" className="btn btn-primary py-2">
                  <Zap className="mr-2 h-4 w-4" />
                  Kiểm tra tiếp
                </Link>
                <Link to="/books" className="btn btn-outline py-2">
                  <BookOpen className="mr-2 h-4 w-4" />
                  Luyện sách
                </Link>
              </div>
            </div>

            <div className="rounded-lg border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-700 dark:bg-gray-800 lg:col-span-2">
              <h2 className="mb-4 text-lg font-semibold text-gray-900 dark:text-white">Phiên gần đây</h2>
              <div className="divide-y divide-gray-200 dark:divide-gray-700">
                {recentSessions.map((session) => (
                  <div key={session.id} className="grid gap-3 py-4 md:grid-cols-[1fr_auto]">
                    <div>
                      <div className="font-medium text-gray-900 dark:text-white">{sessionLabel(session)}</div>
                      <div className="text-sm text-gray-500 dark:text-gray-400">
                        {session.chapterTitle ? `${session.chapterTitle} - ` : ''}
                        {formatDate(session.date)}
                      </div>
                    </div>
                    <div className="grid grid-cols-3 gap-5 text-right text-sm">
                      <div>
                        <div className="font-bold text-blue-600 dark:text-blue-400">{session.wpm}</div>
                        <div className="text-xs text-gray-500">WPM</div>
                      </div>
                      <div>
                        <div className="font-bold text-green-600 dark:text-green-400">{session.accuracy}%</div>
                        <div className="text-xs text-gray-500">Chính xác</div>
                      </div>
                      <div>
                        <div className="font-bold text-red-600 dark:text-red-400">{session.errors}</div>
                        <div className="text-xs text-gray-500">Lỗi</div>
                      </div>
                    </div>
                  </div>
                ))}
              </div>

              <div className="mt-5 text-right">
                <Link to="/leaderboard" className="btn btn-outline px-4 py-2">
                  Xem bảng xếp hạng
                  <ArrowRight className="ml-2 h-4 w-4" />
                </Link>
              </div>
            </div>
          </div>
        </>
      )}
    </div>
  );
};

export default Dashboard;
