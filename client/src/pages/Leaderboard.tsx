import React, { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { Award, CalendarDays, Medal, Trophy } from 'lucide-react';
import { filterHistoryByPeriod, loadLocalTestHistory, type StoredTestResult } from '../utils/localProgress';

type LeaderboardFilter = 'all' | 'today' | 'week' | 'month';

const filterLabels: Record<LeaderboardFilter, string> = {
  all: 'Tất cả',
  today: 'Hôm nay',
  week: 'Tuần',
  month: 'Tháng',
};

const Leaderboard: React.FC = () => {
  const [history, setHistory] = useState<StoredTestResult[]>([]);
  const [filter, setFilter] = useState<LeaderboardFilter>('all');

  useEffect(() => {
    setHistory(loadLocalTestHistory());
  }, []);

  const rankedSessions = useMemo(() => {
    return filterHistoryByPeriod(history, filter)
      .sort((a, b) => {
        if (b.wpm !== a.wpm) return b.wpm - a.wpm;
        if (b.accuracy !== a.accuracy) return b.accuracy - a.accuracy;
        return new Date(b.date).getTime() - new Date(a.date).getTime();
      })
      .slice(0, 10);
  }, [filter, history]);

  const getRankIcon = (rank: number) => {
    if (rank === 1) return <Trophy className="h-6 w-6 text-yellow-500" />;
    if (rank === 2) return <Medal className="h-6 w-6 text-gray-400" />;
    if (rank === 3) return <Award className="h-6 w-6 text-orange-500" />;
    return <span className="flex h-6 w-6 items-center justify-center text-sm font-bold text-gray-500">#{rank}</span>;
  };

  const formatDate = (value: string) => {
    const date = new Date(value);
    if (Number.isNaN(date.getTime())) return 'Không rõ thời gian';
    return date.toLocaleString('vi-VN', {
      day: '2-digit',
      month: '2-digit',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
    });
  };

  const getSessionLabel = (session: StoredTestResult) => {
    if (session.source === 'book') return session.bookTitle || 'Luyện sách';
    return 'Kiểm tra tốc độ';
  };

  return (
    <div className="mx-auto max-w-5xl">
      <div className="mb-8 text-center">
        <h1 className="mb-2 text-3xl font-bold text-gray-900 dark:text-white">Bảng xếp hạng cục bộ</h1>
        <p className="text-gray-600 dark:text-gray-300">
          Xếp hạng các phiên luyện tập đã lưu cục bộ trên thiết bị này.
        </p>
      </div>

      <div className="mb-6 rounded-lg border border-gray-200 bg-white p-4 shadow-sm dark:border-gray-700 dark:bg-gray-800">
        <div className="flex gap-1 rounded-lg bg-gray-100 p-1 dark:bg-gray-700">
          {(Object.keys(filterLabels) as LeaderboardFilter[]).map((filterOption) => (
            <button
              key={filterOption}
              onClick={() => setFilter(filterOption)}
              className={`flex-1 rounded-md px-3 py-2 text-sm font-medium transition-colors ${
                filter === filterOption
                  ? 'bg-white text-blue-700 shadow-sm dark:bg-gray-600 dark:text-blue-200'
                  : 'text-gray-600 hover:text-gray-900 dark:text-gray-300 dark:hover:text-white'
              }`}
            >
              {filterLabels[filterOption]}
            </button>
          ))}
        </div>
      </div>

      <div className="overflow-hidden rounded-lg border border-gray-200 bg-white shadow-sm dark:border-gray-700 dark:bg-gray-800">
        <div className="border-b border-gray-200 p-5 dark:border-gray-700">
          <h2 className="flex items-center text-lg font-semibold text-gray-900 dark:text-white">
            <CalendarDays className="mr-2 h-5 w-5 text-blue-500" />
            Kết quả tốt nhất - {filterLabels[filter]}
          </h2>
        </div>

        {rankedSessions.length > 0 ? (
          <div className="divide-y divide-gray-200 dark:divide-gray-700">
            {rankedSessions.map((session, index) => (
              <div
                key={session.id}
                className="grid gap-4 p-5 transition-colors hover:bg-gray-50 dark:hover:bg-gray-700/40 md:grid-cols-[1fr_auto]"
              >
                <div className="flex items-start gap-4">
                  {getRankIcon(index + 1)}
                  <div>
                    <h3 className="font-semibold text-gray-900 dark:text-white">{getSessionLabel(session)}</h3>
                    <p className="text-sm text-gray-600 dark:text-gray-400">
                      {session.chapterTitle ? `${session.chapterTitle} - ` : ''}
                      {formatDate(session.date)}
                    </p>
                  </div>
                </div>

                <div className="grid grid-cols-3 gap-5 text-right">
                  <div>
                    <div className="text-lg font-bold text-blue-600 dark:text-blue-400">{session.wpm}</div>
                    <div className="text-xs text-gray-500 dark:text-gray-400">WPM</div>
                  </div>
                  <div>
                    <div className="text-lg font-bold text-green-600 dark:text-green-400">{session.accuracy}%</div>
                    <div className="text-xs text-gray-500 dark:text-gray-400">Chính xác</div>
                  </div>
                  <div>
                    <div className="text-lg font-bold text-red-600 dark:text-red-400">{session.errors}</div>
                    <div className="text-xs text-gray-500 dark:text-gray-400">Lỗi</div>
                  </div>
                </div>
              </div>
            ))}
          </div>
        ) : (
          <div className="p-12 text-center text-gray-500 dark:text-gray-400">
            <Trophy className="mx-auto mb-4 h-16 w-16 opacity-50" />
            <h3 className="mb-2 text-lg font-medium text-gray-700 dark:text-gray-200">Chưa có dữ liệu trong khoảng này</h3>
            <p className="mb-5">Hoàn thành một bài kiểm tra hoặc một chương sách để tạo bảng xếp hạng offline.</p>
            <Link to="/test" className="btn btn-primary px-5 py-2">
              Bắt đầu kiểm tra
            </Link>
          </div>
        )}
      </div>
    </div>
  );
};

export default Leaderboard;
