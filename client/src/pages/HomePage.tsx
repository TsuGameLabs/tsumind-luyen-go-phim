import React, { useEffect, useState } from 'react';
import { Link } from 'react-router';
import { ArrowRight, BarChart3, BookOpen, Keyboard, Target, Trophy, Zap } from 'lucide-react';
import { getLocalStats, type LocalStats } from '../utils/localProgress';

const HomePage: React.FC = () => {
  const [stats, setStats] = useState<LocalStats>(() => getLocalStats());

  useEffect(() => {
    const updateStats = () => setStats(getLocalStats());
    window.addEventListener('storage', updateStats);
    window.addEventListener('focus', updateStats);
    return () => {
      window.removeEventListener('storage', updateStats);
      window.removeEventListener('focus', updateStats);
    };
  }, []);

  const featureCards = [
    {
      title: 'Kiểm tra tốc độ',
      description: 'Chọn thời lượng, độ khó và loại nội dung để đo WPM, độ chính xác và số lỗi.',
      to: '/test',
      icon: Keyboard,
      color: 'text-blue-600 dark:text-blue-400',
    },
    {
      title: 'Luyện tập sách',
      description: 'Gõ theo các đoạn sách offline, theo dõi tiến độ theo chương và lưu kết quả.',
      to: '/books',
      icon: BookOpen,
      color: 'text-green-600 dark:text-green-400',
    },
    {
      title: 'Bảng xếp hạng',
      description: 'Xem các phiên có kết quả tốt nhất trên thiết bị này theo ngày, tuần hoặc tháng.',
      to: '/leaderboard',
      icon: Trophy,
      color: 'text-yellow-600 dark:text-yellow-400',
    },
    {
      title: 'Bảng điều khiển',
      description: 'Theo dõi xu hướng luyện tập, tổng thời gian, WPM trung bình và phiên gần đây.',
      to: '/dashboard',
      icon: BarChart3,
      color: 'text-purple-600 dark:text-purple-400',
    },
  ];

  return (
    <div className="space-y-12">
      <section className="py-12 text-center md:py-16">
        <div className="mx-auto max-w-4xl">
          <Keyboard className="mx-auto mb-5 h-16 w-16 text-blue-500" />
          <h1 className="mb-4 text-4xl font-bold leading-tight text-gray-900 dark:text-white md:text-5xl md:leading-tight">
            Luyện Gõ Phím
          </h1>
          <p className="mx-auto mb-8 max-w-2xl text-lg text-gray-600 dark:text-gray-300">
            Bộ luyện gõ phím ngoại tuyến, hỗ trợ kiểm tra tốc độ, luyện theo sách và theo dõi tiến bộ trên cùng một thiết bị.
          </p>

          <div className="flex flex-col justify-center gap-3 sm:flex-row">
            <Link to="/test" className="btn btn-primary px-6 py-3 text-base">
              Bắt đầu kiểm tra
              <ArrowRight className="ml-2 h-4 w-4" />
            </Link>
            <Link to="/books" className="btn btn-outline px-6 py-3 text-base">
              Luyện với sách
            </Link>
          </div>
        </div>
      </section>

      <section className="grid grid-cols-2 gap-4 md:grid-cols-4">
        <div className="rounded-lg border border-gray-200 bg-white p-5 text-center shadow-sm dark:border-gray-700 dark:bg-gray-800">
          <Zap className="mx-auto mb-2 h-5 w-5 text-blue-500" />
          <div className="text-2xl font-bold text-gray-900 dark:text-white">{stats.bestWpm}</div>
          <div className="text-sm text-gray-600 dark:text-gray-400">WPM cao nhất</div>
        </div>
        <div className="rounded-lg border border-gray-200 bg-white p-5 text-center shadow-sm dark:border-gray-700 dark:bg-gray-800">
          <Target className="mx-auto mb-2 h-5 w-5 text-green-500" />
          <div className="text-2xl font-bold text-gray-900 dark:text-white">{stats.avgAccuracy}%</div>
          <div className="text-sm text-gray-600 dark:text-gray-400">Độ chính xác TB</div>
        </div>
        <div className="rounded-lg border border-gray-200 bg-white p-5 text-center shadow-sm dark:border-gray-700 dark:bg-gray-800">
          <BarChart3 className="mx-auto mb-2 h-5 w-5 text-purple-500" />
          <div className="text-2xl font-bold text-gray-900 dark:text-white">{stats.totalTests}</div>
          <div className="text-sm text-gray-600 dark:text-gray-400">Phiên đã lưu</div>
        </div>
        <div className="rounded-lg border border-gray-200 bg-white p-5 text-center shadow-sm dark:border-gray-700 dark:bg-gray-800">
          <Trophy className="mx-auto mb-2 h-5 w-5 text-orange-500" />
          <div className="text-2xl font-bold text-gray-900 dark:text-white">{stats.streakDays}</div>
          <div className="text-sm text-gray-600 dark:text-gray-400">Ngày liên tiếp</div>
        </div>
      </section>

      <section className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        {featureCards.map((item) => {
          const Icon = item.icon;
          return (
            <Link
              key={item.to}
              to={item.to}
              className="rounded-lg border border-gray-200 bg-white p-5 shadow-sm transition-colors hover:border-blue-300 hover:bg-blue-50/40 dark:border-gray-700 dark:bg-gray-800 dark:hover:border-blue-700 dark:hover:bg-blue-900/10"
            >
              <Icon className={`mb-4 h-7 w-7 ${item.color}`} />
              <h2 className="mb-2 text-lg font-semibold text-gray-900 dark:text-white">{item.title}</h2>
              <p className="text-sm leading-6 text-gray-600 dark:text-gray-400">{item.description}</p>
            </Link>
          );
        })}
      </section>
    </div>
  );
};

export default HomePage;
