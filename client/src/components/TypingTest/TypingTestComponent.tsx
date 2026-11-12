import React, { useState, useEffect, useCallback, useRef } from 'react';
import { Clock, Pause, Play, Target, Zap, TrendingUp } from 'lucide-react';
import KeyboardVisualizer from './KeyboardVisualizer';

interface TypingTestProps {
  text?: string;
  duration?: number;
  onComplete?: (results: TestResults) => void;
}

interface TestResults {
  wpm: number;
  accuracy: number;
  errors: number;
  consistency: number;
  wordsTyped: number;
  timeSpent: number;
}

interface CharState {
  char: string;
  status: 'pending' | 'correct' | 'incorrect' | 'current';
}

const defaultText = "Con cáo nâu nhanh nhẹn nhảy qua con chó lười. Bài luyện gõ này có đủ ký tự và giúp bạn tập trung vào độ chính xác cùng tốc độ. Hãy cố gắng giữ tư thế đúng và sử dụng cả mười ngón tay.";

const normalizeTypingChar = (value: string) =>
  value
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
    .replace(/Đ/g, 'd')
    .toLowerCase();

const isTypingMatch = (input: string, target: string) => {
  if (target === ' ' || target === '\n' || target === '\t') {
    return input === target;
  }

  return normalizeTypingChar(input) === normalizeTypingChar(target);
};

const TypingTestComponent: React.FC<TypingTestProps> = ({ 
  text = defaultText,
  duration = 60,
  onComplete
}) => {
  const [charStates, setCharStates] = useState<CharState[]>([]);
  const [currentIndex, setCurrentIndex] = useState(0);
  const [isStarted, setIsStarted] = useState(false);
  const [isFinished, setIsFinished] = useState(false);
  const [timeLeft, setTimeLeft] = useState(duration);
  const [startTime, setStartTime] = useState<number | null>(null);
  const [userInput, setUserInput] = useState('');
  const [errors, setErrors] = useState(0);
  const [wpmHistory, setWpmHistory] = useState<number[]>([]);
  const [isPaused, setIsPaused] = useState(false);
  const hasReportedRef = useRef(false);
  const typingAreaRef = useRef<HTMLDivElement | null>(null);
  const pauseStartedRef = useRef<number | null>(null);

  // Initialize character states and reset the session when content/settings change.
  useEffect(() => {
    const states: CharState[] = text.split('').map(char => ({
      char,
      status: 'pending'
    }));
    if (states.length > 0) {
      states[0].status = 'current';
    }
    setCharStates(states);
    setCurrentIndex(0);
    setIsStarted(false);
    setIsFinished(false);
    setTimeLeft(duration);
    setStartTime(null);
    setUserInput('');
    setErrors(0);
    setWpmHistory([]);
    setIsPaused(false);
    pauseStartedRef.current = null;
    hasReportedRef.current = false;
  }, [text, duration]);

  // Timer logic
  useEffect(() => {
    let interval: ReturnType<typeof setInterval>;
    
    if (isStarted && !isFinished && !isPaused && timeLeft > 0) {
      interval = setInterval(() => {
        setTimeLeft(prev => {
          if (prev <= 1) {
            setIsFinished(true);
            return 0;
          }
          return prev - 1;
        });
      }, 1000);
    }

    return () => clearInterval(interval);
  }, [isStarted, isFinished, isPaused, timeLeft]);

  const calculateWPM = useCallback(() => {
    if (!startTime) return 0;
    const timeElapsed = (Date.now() - startTime) / 1000 / 60; // in minutes
    const wordsTyped = userInput.length / 5; // standard 5 characters per word
    return timeElapsed > 0 ? Math.round(wordsTyped / timeElapsed) : 0;
  }, [startTime, userInput]);

  const calculateAccuracy = useCallback(() => {
    if (userInput.length === 0) return 100;
    const correctChars = charStates.slice(0, currentIndex).filter(state => state.status === 'correct').length;
    return Math.round((correctChars / userInput.length) * 100);
  }, [charStates, currentIndex, userInput]);

  const calculateConsistency = useCallback(() => {
    if (wpmHistory.length < 2) return 100;
    const average = wpmHistory.reduce((sum, wpm) => sum + wpm, 0) / wpmHistory.length;
    if (average <= 0) return 100;
    const variance = wpmHistory.reduce((sum, wpm) => sum + Math.pow(wpm - average, 2), 0) / wpmHistory.length;
    const standardDeviation = Math.sqrt(variance);
    const consistency = Math.max(0, 100 - (standardDeviation / average) * 100);
    return Math.round(consistency);
  }, [wpmHistory]);

  // Calculate WPM periodically for the local session.
  useEffect(() => {
    if (!isStarted || isFinished || isPaused) return;

    const interval = setInterval(() => {
      const currentWpm = calculateWPM();
      setWpmHistory(prev => [...prev.slice(-9), currentWpm]);
    }, 1000);

    return () => clearInterval(interval);
  }, [isStarted, isFinished, isPaused, calculateWPM]);

  const handleKeyPress = useCallback((event: React.KeyboardEvent) => {
    if (isFinished || isPaused) return;

    // Start the test on first keypress
    if (!isStarted) {
      setIsStarted(true);
      setStartTime(Date.now());
    }

    const key = event.key;

    // Handle backspace
    if (key === 'Backspace') {
      event.preventDefault();
      if (currentIndex > 0) {
        const newIndex = currentIndex - 1;
        setCurrentIndex(newIndex);
        setUserInput(prev => prev.slice(0, -1));
        
        setCharStates(prev => prev.map((state, index) => ({
          ...state,
          status: index === newIndex ? 'current' : 
                 index < newIndex ? state.status : 'pending'
        })));
      }
      return;
    }

    const targetChar = text[currentIndex];
    const typedChar =
      key === 'Enter' && targetChar === '\n'
        ? '\n'
        : key === 'Tab' && targetChar === '\t'
          ? '\t'
          : key;

    // Handle regular character input
    if (typedChar.length === 1) {
      event.preventDefault();
      
      if (currentIndex >= text.length) return;

      const isCorrect = isTypingMatch(typedChar, targetChar);
      setUserInput(prev => prev + typedChar);
      
      if (!isCorrect) {
        setErrors(prev => prev + 1);
      }

      setCharStates(prev => prev.map((state, index) => {
        if (index === currentIndex) {
          return { ...state, status: isCorrect ? 'correct' : 'incorrect' };
        } else if (index === currentIndex + 1) {
          return { ...state, status: 'current' };
        }
        return state;
      }));

      const newIndex = currentIndex + 1;
      setCurrentIndex(newIndex);

      // Check if test is complete
      if (newIndex >= text.length) {
        setIsFinished(true);
      }
    }
  }, [isStarted, isFinished, isPaused, currentIndex, text]);

  // Complete test and call onComplete
  useEffect(() => {
    if (isFinished && onComplete && startTime && !hasReportedRef.current) {
      hasReportedRef.current = true;
      const finalWpm = calculateWPM();
      const accuracy = calculateAccuracy();
      const consistency = calculateConsistency();
      const elapsedSeconds = Math.round((Date.now() - startTime) / 1000);
      const timeSpent = Math.max(1, Math.min(duration, elapsedSeconds || duration - timeLeft));
      
      const results: TestResults = {
        wpm: finalWpm,
        accuracy,
        errors,
        consistency,
        wordsTyped: Math.round(userInput.length / 5),
        timeSpent
      };
      
      onComplete(results);
    }
  }, [isFinished, onComplete, startTime, calculateWPM, calculateAccuracy, calculateConsistency, duration, timeLeft, errors, userInput]);

  const currentWpm = calculateWPM();
  const currentAccuracy = calculateAccuracy();
  const currentConsistency = calculateConsistency();
  const progress = text.length > 0 ? Math.min(100, Math.round((currentIndex / text.length) * 100)) : 0;
  const canPause = isStarted && !isFinished;

  const togglePaused = () => {
    if (!canPause) return;
    setIsPaused((value) => {
      const next = !value;
      if (value) {
        const pauseStarted = pauseStartedRef.current;
        if (pauseStarted && startTime) {
          setStartTime(startTime + (Date.now() - pauseStarted));
        }
        pauseStartedRef.current = null;
        window.setTimeout(() => typingAreaRef.current?.focus(), 0);
      } else {
        pauseStartedRef.current = Date.now();
      }
      return next;
    });
  };

  const resetTest = () => {
    setCurrentIndex(0);
    setIsStarted(false);
    setIsFinished(false);
    setTimeLeft(duration);
    setStartTime(null);
    setUserInput('');
    setErrors(0);
    setWpmHistory([]);
    setIsPaused(false);
    pauseStartedRef.current = null;
    hasReportedRef.current = false;
    
    const states: CharState[] = text.split('').map(char => ({
      char,
      status: 'pending'
    }));
    if (states.length > 0) {
      states[0].status = 'current';
    }
    setCharStates(states);
  };

  return (
    <div className="max-w-4xl mx-auto p-6">
      {/* Stats Bar */}
      <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-6">
        <div className="bg-white dark:bg-gray-800 p-4 rounded-lg shadow-sm border">
          <div className="flex items-center space-x-2">
            <Clock className="w-5 h-5 text-blue-500" />
            <div>
              <p className="text-sm text-gray-600 dark:text-gray-400">Thời gian</p>
              <p className="text-xl font-bold text-gray-900 dark:text-white">{timeLeft}s</p>
            </div>
          </div>
        </div>
        
        <div className="bg-white dark:bg-gray-800 p-4 rounded-lg shadow-sm border">
          <div className="flex items-center space-x-2">
            <Zap className="w-5 h-5 text-green-500" />
            <div>
              <p className="text-sm text-gray-600 dark:text-gray-400">Từ/phút</p>
              <p className="text-xl font-bold text-gray-900 dark:text-white">{currentWpm}</p>
            </div>
          </div>
        </div>
        
        <div className="bg-white dark:bg-gray-800 p-4 rounded-lg shadow-sm border">
          <div className="flex items-center space-x-2">
            <Target className="w-5 h-5 text-orange-500" />
            <div>
              <p className="text-sm text-gray-600 dark:text-gray-400">Độ chính xác</p>
              <p className="text-xl font-bold text-gray-900 dark:text-white">{currentAccuracy}%</p>
            </div>
          </div>
        </div>
        
        <div className="bg-white dark:bg-gray-800 p-4 rounded-lg shadow-sm border">
          <div className="flex items-center space-x-2">
            <TrendingUp className="w-5 h-5 text-purple-500" />
            <div>
              <p className="text-sm text-gray-600 dark:text-gray-400">Tính nhất quán</p>
              <p className="text-xl font-bold text-gray-900 dark:text-white">{currentConsistency}%</p>
            </div>
          </div>
        </div>
      </div>

      {/* Typing Area */}
      <div className="bg-white dark:bg-gray-800 rounded-lg shadow-sm border p-6 mb-6">
        <div className="mb-4 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div className="h-2 flex-1 overflow-hidden rounded-full bg-gray-200 dark:bg-gray-700" aria-label="Tiến độ">
            <div
              className="h-full rounded-full bg-gradient-to-r from-blue-500 to-emerald-500 transition-all"
              style={{ width: `${progress}%` }}
            />
          </div>
          <div className="text-sm font-semibold text-gray-600 dark:text-gray-300">{progress}%</div>
        </div>
        <div 
          ref={typingAreaRef}
          className="typing-area focus:outline-none"
          tabIndex={0}
          onKeyDown={handleKeyPress}
          role="textbox"
          aria-label="Vùng gõ bài kiểm tra"
        >
          <div className="text-content font-mono text-xl leading-relaxed">
            {charStates.map((charState, index) => {
              // Handle space characters specially
              if (charState.char === ' ') {
                return (
                  <span
                    key={index}
                    className={`char-space ${
                      charState.status === 'correct' ? 'char-correct' : 
                      charState.status === 'incorrect' ? 'char-incorrect' :
                      charState.status === 'current' ? 'char-current' : 
                      'char-pending'
                    }`}
                  >
                    {' '}
                  </span>
                );
              }
              
              return (
                <span
                  key={index}
                  className={`${
                    charState.status === 'correct' ? 'char-correct' : 
                    charState.status === 'incorrect' ? 'char-incorrect' :
                    charState.status === 'current' ? 'char-current' : 
                    'char-pending'
                  }`}
                >
                  {charState.char}
                </span>
              );
            })}
          </div>
        </div>
        
        {!isStarted && (
          <p className="text-center text-gray-500 dark:text-gray-400 mt-4">
            Nhấn vào đây và bắt đầu gõ để bắt đầu bài kiểm tra
          </p>
        )}
        {isPaused && (
          <p className="mt-4 rounded-md bg-amber-50 px-4 py-3 text-center font-semibold text-amber-800 dark:bg-amber-900/30 dark:text-amber-100">
            Bài kiểm tra đang tạm dừng
          </p>
        )}
      </div>

      {/* Keyboard Visualizer */}
      <KeyboardVisualizer 
        currentChar={charStates[currentIndex]?.char || ''}
        nextChar={charStates[currentIndex + 1]?.char || ''}
        highlightMode="both"
        showFingerPosition={true}
      />

      {/* Controls */}
      <div className="flex flex-wrap justify-center gap-3">
        <button
          onClick={togglePaused}
          disabled={!canPause}
          className="btn btn-secondary px-6 py-2"
        >
          {isPaused ? <Play className="mr-2 h-4 w-4" /> : <Pause className="mr-2 h-4 w-4" />}
          {isPaused ? 'Tiếp tục' : 'Tạm dừng'}
        </button>
        <button
          onClick={resetTest}
          className="btn btn-outline px-6 py-2"
        >
          Đặt lại
        </button>
        
        {isFinished && (
          <button
            onClick={resetTest}
            className="btn btn-primary px-6 py-2"
          >
            Thử lại
          </button>
        )}
      </div>
    </div>
  );
};

export default TypingTestComponent;
