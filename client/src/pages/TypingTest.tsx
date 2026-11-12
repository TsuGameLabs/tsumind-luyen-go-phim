import React, { useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { BarChart3, RotateCcw, Settings, Trophy } from 'lucide-react';
import TypingTestComponent from '../components/TypingTest/TypingTestComponent';
import {
  DIFFICULTY_LABELS,
  TEST_TYPE_LABELS,
  getPracticeText,
  type Difficulty,
  type TestType,
} from '../data/practiceContent';
import { saveLocalTestResult, type TestResultMetrics } from '../utils/localProgress';

interface TestSettings {
  duration: number;
  difficulty: Difficulty;
  testType: TestType;
}

const durationOptions = [
  { value: 15, label: '15 giây' },
  { value: 30, label: '30 giây' },
  { value: 60, label: '1 phút' },
  { value: 120, label: '2 phút' },
  { value: 300, label: '5 phút' },
];

const TypingTest: React.FC = () => {
  const navigate = useNavigate();
  const [settings, setSettings] = useState<TestSettings>({
    duration: 60,
    difficulty: 'intermediate',
    testType: 'sentences',
  });
  const [showResults, setShowResults] = useState(false);
  const [testResults, setTestResults] = useState<TestResultMetrics | null>(null);
  const [sessionKey, setSessionKey] = useState(0);

  const testText = useMemo(
    () => getPracticeText(settings.testType, settings.difficulty),
    [settings.difficulty, settings.testType],
  );

  const handleSettingChange = (nextSettings: Partial<TestSettings>) => {
    setSettings((current) => ({ ...current, ...nextSettings }));
    setShowResults(false);
    setTestResults(null);
    setSessionKey((value) => value + 1);
  };

  const handleTestComplete = (results: TestResultMetrics) => {
    setTestResults(results);
    setShowResults(true);

    saveLocalTestResult({
      source: 'test',
      testType: settings.testType,
      difficulty: settings.difficulty,
      duration: settings.duration,
      textContent: testText,
      ...results,
    });
  };

  const resetTest = () => {
    setShowResults(false);
    setTestResults(null);
    setSessionKey((value) => value + 1);
  };

  const getPerformanceLevel = (wpm: number, accuracy: number) => {
    if (wpm >= 80 && accuracy >= 95) return { level: 'Xuất sắc', color: 'text-green-700', bgColor: 'bg-green-100 dark:bg-green-900/30 dark:text-green-300' };
    if (wpm >= 60 && accuracy >= 90) return { level: 'Rất tốt', color: 'text-blue-700', bgColor: 'bg-blue-100 dark:bg-blue-900/30 dark:text-blue-300' };
    if (wpm >= 40 && accuracy >= 85) return { level: 'Tốt', color: 'text-yellow-700', bgColor: 'bg-yellow-100 dark:bg-yellow-900/30 dark:text-yellow-300' };
    if (wpm >= 20 && accuracy >= 80) return { level: 'Khá', color: 'text-orange-700', bgColor: 'bg-orange-100 dark:bg-orange-900/30 dark:text-orange-300' };
    return { level: 'Cần luyện thêm', color: 'text-red-700', bgColor: 'bg-red-100 dark:bg-red-900/30 dark:text-red-300' };
  };

  return (
    <div className="mx-auto max-w-6xl">
      <div className="mb-8 text-center">
        <h1 className="mb-2 text-3xl font-bold text-gray-900 dark:text-white">Kiểm tra tốc độ gõ phím</h1>
        <p className="text-gray-600 dark:text-gray-300">
          Nội dung luyện tập được tải cục bộ để chạy ổn định khi không có backend.
        </p>
      </div>

      <div className="mb-6 rounded-lg border border-gray-200 bg-white p-6 shadow-sm dark:border-gray-700 dark:bg-gray-800">
        <div className="mb-4 flex items-center">
          <Settings className="mr-2 h-5 w-5 text-gray-500" />
          <h2 className="text-lg font-semibold text-gray-900 dark:text-white">Cài đặt kiểm tra</h2>
        </div>

        <div className="grid grid-cols-1 gap-4 md:grid-cols-3">
          <div>
            <label className="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300">Thời lượng</label>
            <select
              value={settings.duration}
              onChange={(event) => handleSettingChange({ duration: Number(event.target.value) })}
              className="input w-full"
            >
              {durationOptions.map((option) => (
                <option key={option.value} value={option.value}>
                  {option.label}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300">Độ khó</label>
            <select
              value={settings.difficulty}
              onChange={(event) => handleSettingChange({ difficulty: event.target.value as Difficulty })}
              className="input w-full"
            >
              {(Object.keys(DIFFICULTY_LABELS) as Difficulty[]).map((difficulty) => (
                <option key={difficulty} value={difficulty}>
                  {DIFFICULTY_LABELS[difficulty]}
                </option>
              ))}
            </select>
          </div>

          <div>
            <label className="mb-2 block text-sm font-medium text-gray-700 dark:text-gray-300">Loại kiểm tra</label>
            <select
              value={settings.testType}
              onChange={(event) => handleSettingChange({ testType: event.target.value as TestType })}
              className="input w-full"
            >
              {(Object.keys(TEST_TYPE_LABELS) as TestType[]).map((testType) => (
                <option key={testType} value={testType}>
                  {TEST_TYPE_LABELS[testType]}
                </option>
              ))}
            </select>
          </div>
        </div>
      </div>

      {showResults && testResults && (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black bg-opacity-50 p-4">
          <div className="w-full max-w-md rounded-lg bg-white p-6 shadow-xl dark:bg-gray-800">
            <div className="mb-6 text-center">
              <Trophy className="mx-auto mb-3 h-12 w-12 text-yellow-500" />
              <h2 className="mb-2 text-2xl font-bold text-gray-900 dark:text-white">Hoàn thành kiểm tra</h2>
              {(() => {
                const performance = getPerformanceLevel(testResults.wpm, testResults.accuracy);
                return (
                  <span className={`inline-block rounded-full px-3 py-1 text-sm font-medium ${performance.color} ${performance.bgColor}`}>
                    {performance.level}
                  </span>
                );
              })()}
            </div>

            <div className="mb-6 grid grid-cols-2 gap-4">
              <div className="rounded-lg bg-gray-50 p-3 text-center dark:bg-gray-700">
                <div className="text-2xl font-bold text-blue-600 dark:text-blue-400">{testResults.wpm}</div>
                <div className="text-sm text-gray-600 dark:text-gray-400">WPM</div>
              </div>
              <div className="rounded-lg bg-gray-50 p-3 text-center dark:bg-gray-700">
                <div className="text-2xl font-bold text-green-600 dark:text-green-400">{testResults.accuracy}%</div>
                <div className="text-sm text-gray-600 dark:text-gray-400">Độ chính xác</div>
              </div>
              <div className="rounded-lg bg-gray-50 p-3 text-center dark:bg-gray-700">
                <div className="text-2xl font-bold text-purple-600 dark:text-purple-400">{testResults.consistency}%</div>
                <div className="text-sm text-gray-600 dark:text-gray-400">Tính nhất quán</div>
              </div>
              <div className="rounded-lg bg-gray-50 p-3 text-center dark:bg-gray-700">
                <div className="text-2xl font-bold text-red-600 dark:text-red-400">{testResults.errors}</div>
                <div className="text-sm text-gray-600 dark:text-gray-400">Lỗi</div>
              </div>
            </div>

            <div className="flex gap-3">
              <button onClick={resetTest} className="btn btn-primary flex-1 py-2">
                <RotateCcw className="mr-2 h-4 w-4" />
                Thử lại
              </button>
              <button onClick={() => navigate('/dashboard')} className="btn btn-outline flex-1 py-2">
                <BarChart3 className="mr-2 h-4 w-4" />
                Tiến độ
              </button>
            </div>
          </div>
        </div>
      )}

      <TypingTestComponent
        key={`${sessionKey}-${settings.duration}-${settings.difficulty}-${settings.testType}`}
        text={testText}
        duration={settings.duration}
        onComplete={handleTestComplete}
      />

      <div className="mt-8 rounded-lg border border-blue-100 bg-blue-50 p-6 dark:border-blue-900/40 dark:bg-blue-900/20">
        <h3 className="mb-3 text-lg font-semibold text-blue-900 dark:text-blue-100">Mẹo gõ phím</h3>
        <div className="grid gap-4 text-sm leading-6 text-blue-800 dark:text-blue-200 md:grid-cols-2">
          <ul className="list-disc space-y-2 pl-5">
            <li>Giữ cổ tay thẳng và thả lỏng vai.</li>
            <li>Dùng đủ mười ngón tay để giảm chuyển động thừa.</li>
            <li>Ưu tiên độ chính xác trước khi tăng tốc.</li>
          </ul>
          <ul className="list-disc space-y-2 pl-5">
            <li>Nghỉ ngắn giữa các phiên luyện tập dài.</li>
            <li>Đọc trước cụm từ tiếp theo để giữ nhịp ổn định.</li>
            <li>Xem bảng điều khiển sau mỗi phiên để nhận ra xu hướng.</li>
          </ul>
        </div>
      </div>
    </div>
  );
};

export default TypingTest;
