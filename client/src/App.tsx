import { BrowserRouter as Router, Navigate, Routes, Route } from 'react-router-dom';
import { Toaster } from 'react-hot-toast';
import { useState } from 'react';
import { ThemeProvider } from './contexts/ThemeContext';
import Header from './components/Layout/Header';
import Footer from './components/Layout/Footer';
import AIAssistant from './components/AIAssistant';
import HomePage from './pages/HomePage';
import TypingTest from './pages/TypingTest';
import BookPractice from './pages/BookPractice';
import Dashboard from './pages/Dashboard';
import Leaderboard from './pages/Leaderboard';

function App() {
  const [isAIAssistantOpen, setIsAIAssistantOpen] = useState(false);

  return (
    <ThemeProvider>
      <Router basename="/">
        <div className="min-h-screen bg-gray-50 dark:bg-gray-900 transition-colors">
          <Header />
          <main className="container mx-auto px-4 py-8">
            <Routes>
              <Route path="/" element={<HomePage />} />
              <Route path="/test" element={<TypingTest />} />
              <Route path="/books" element={<BookPractice />} />
              <Route path="/dashboard" element={<Dashboard />} />
              <Route path="/profile" element={<Navigate to="/dashboard" replace />} />
              <Route path="/leaderboard" element={<Leaderboard />} />
              <Route path="*" element={<Navigate to="/" replace />} />
            </Routes>
          </main>
          <Footer />
          <AIAssistant 
            isOpen={isAIAssistantOpen} 
            onToggle={() => setIsAIAssistantOpen(!isAIAssistantOpen)}
          />

          <Toaster 
            position="top-right"
            toastOptions={{
              duration: 4000,
              style: {
                background: 'var(--background)',
                color: 'var(--foreground)',
                border: '1px solid var(--border)',
              },
            }}
          />
        </div>
      </Router>
    </ThemeProvider>
  );
}

export default App;
