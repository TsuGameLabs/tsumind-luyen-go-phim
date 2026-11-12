import React, { useState, useRef, useEffect } from 'react';
import { Send, Bot, User, X, Minimize2, Maximize2, Loader, Zap } from 'lucide-react';

interface Message {
  id: string;
  role: 'user' | 'assistant';
  content: string;
  timestamp: Date;
  isStreaming?: boolean;
}

interface AIAssistantProps {
  isOpen?: boolean;
  onToggle?: () => void;
}

const formatAssistantContent = (content: string) => content.replace(/\*/g, '');

const AIAssistant: React.FC<AIAssistantProps> = ({ isOpen = false, onToggle }) => {
  const [messages, setMessages] = useState<Message[]>(() => {
    // Load messages from sessionStorage on component mount
    try {
      const savedMessages = sessionStorage.getItem('aiAssistantMessages');
      if (savedMessages) {
        const parsed = JSON.parse(savedMessages);
        // Convert timestamp strings back to Date objects
        return parsed.map((msg: any) => ({
          ...msg,
          timestamp: new Date(msg.timestamp)
        }));
      }
    } catch (error) {
      console.error('Error loading saved messages:', error);
    }
    
    // Default welcome message if no saved messages
    return [
      {
        id: '1',
        role: 'assistant',
        content: "👋 Xin chào! Tôi là trợ lý gõ phím của bạn. Tôi có thể giúp bạn với:\n\n• Mẹo kỹ thuật gõ phím\n• Chiến lược tăng tốc độ\n• Lời khuyên về tư thế\n• Đề xuất bài tập\n• Giải thích lỗi gõ phím\n\nBạn muốn biết điều gì hôm nay?",
        timestamp: new Date()
      }
    ];
  });
  const [inputMessage, setInputMessage] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const [isMinimized, setIsMinimized] = useState(() => {
    // Load minimized state from sessionStorage
    const saved = sessionStorage.getItem('aiAssistantMinimized');
    return saved ? JSON.parse(saved) : false;
  });
  const messagesEndRef = useRef<HTMLDivElement>(null);
  const inputRef = useRef<HTMLTextAreaElement>(null);

  // Auto-scroll to bottom when new messages arrive
  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  // Save messages to sessionStorage whenever messages change
  useEffect(() => {
    try {
      sessionStorage.setItem('aiAssistantMessages', JSON.stringify(messages));
    } catch (error) {
      console.error('Error saving messages:', error);
    }
  }, [messages]);

  // Save minimized state to sessionStorage
  useEffect(() => {
    try {
      sessionStorage.setItem('aiAssistantMinimized', JSON.stringify(isMinimized));
    } catch (error) {
      console.error('Error saving minimized state:', error);
    }
  }, [isMinimized]);

  // Quick suggestions for common typing questions
  const quickSuggestions = [
    "Làm thế nào để tăng tốc độ gõ?",
    "Cách đặt ngón tay đúng như thế nào?",
    "Làm sao để giảm lỗi gõ?",
    "Thói quen tốt cho những phiên gõ dài?",
    "Làm sao để giữ tư thế chuẩn khi gõ?"
  ];

  const sendMessage = async (messageOverride?: string) => {
    const messageText = (messageOverride ?? inputMessage).trim();
    if (!messageText || isLoading) return;

    const userMessage: Message = {
      id: Date.now().toString(),
      role: 'user',
      content: messageText,
      timestamp: new Date()
    };

    setMessages(prev => [...prev, userMessage]);
    setInputMessage('');
    setIsLoading(true);

    try {
      // Simulate AI response (in a real app, you'd call an AI API)
      const response = await simulateAIResponse(userMessage.content);
      
      const assistantMessage: Message = {
        id: (Date.now() + 1).toString(),
        role: 'assistant',
        content: response,
        timestamp: new Date()
      };

      setMessages(prev => [...prev, assistantMessage]);
    } catch (error) {
      console.error('Error getting AI response:', error);
      
      const errorMessage: Message = {
        id: (Date.now() + 1).toString(),
        role: 'assistant',
        content: "Xin lỗi, tôi gặp sự cố khi trả lời. Vui lòng thử lại sau hoặc kiểm tra kết nối của bạn.",
        timestamp: new Date()
      };

      setMessages(prev => [...prev, errorMessage]);
    } finally {
      setIsLoading(false);
    }
  };

  // Simulate AI responses (replace with actual AI API in production)
  const simulateAIResponse = async (userInput: string): Promise<string> => {
    const input = userInput.toLowerCase();
    
    // Simulate network delay
    await new Promise(resolve => setTimeout(resolve, 1000 + Math.random() * 2000));
    
    // Pattern matching for common typing questions
    if (input.includes('speed') || input.includes('fast') || input.includes('tốc độ') || input.includes('nhanh')) {
      return "🚀 Tăng tốc độ gõ:\n\n1. Ưu tiên độ chính xác - Tốc độ sẽ tự nhiên tăng khi tay quen\n2. Sử dụng đủ 10 ngón tay - Học vị trí hàng chính đúng (ASDF-JKL;)\n3. Luyện tập đều đặn - 15-20 phút mỗi ngày tốt hơn những buổi dài\n4. Đừng nhìn bàn phím - Rèn ngón tay tìm phím bằng cảm giác\n5. Gõ theo nhịp - Duy trì tốc độ ổn định thay vì vội vàng\n\nMục tiêu tiến bộ: 20→30→40→50+ WPM qua nhiều tuần luyện tập.";
    }
    
    if (input.includes('finger') || input.includes('placement') || input.includes('position') || input.includes('ngón') || input.includes('vị trí')) {
      return "✋ Vị trí đặt ngón tay đúng:\n\nHàng chính:\n• Tay trái: A(cái út), S(nhẫn), D(giữa), F(trỏ)\n• Tay phải: J(trỏ), K(giữa), L(nhẫn), ;(cái út)\n• Ngón cái nghỉ trên cách khoảng\n\nPhân chia phím:\n• Ngón út: Q,A,Z + số 1,0 + dấu câu\n• Ngón áp út: W,S,X + số 2,9\n• Ngón giữa: E,D,C + số 3,8\n• Ngón trỏ: R,T,F,G + Y,U,H,J + số 4,5,6,7\n\n💡 Giữ cổ tay thẳng và ngón tay hơi cong như đang giữ một quả bóng nhỏ!";
    }
    
    if (input.includes('error') || input.includes('mistake') || input.includes('accuracy') || input.includes('lỗi') || input.includes('chính xác')) {
      return "🎯 Giảm lỗi gõ:\n\n1. Giảm tốc ban đầu - Xây dựng độ chính xác trước tốc độ\n2. Tập trung vào phím khó - Luyện các tổ hợp chữ dễ sai\n3. Dùng ánh sáng tốt - Nhìn màn hình rõ giúp gõ chính xác\n4. Nghỉ giải lao - Mệt mỏi gây lỗi nhiều hơn\n5. Luyện từ phổ biến - Thành thạo các từ dùng nhiều trước\n\nPhân tích lỗi:\n• Ghi nhận phím bạn gõ sai nhiều nhất\n• Luyện các tổ hợp đó thường xuyên\n• Dùng bài tập gõ tập trung vào điểm yếu\n\n🎮 Thử các chế độ luyện tập của chúng tôi để khắc phục điểm yếu!";
    }
    
    if (input.includes('posture') || input.includes('ergonomic') || input.includes('health') || input.includes('tư thế') || input.includes('ergonomics')) {
      return "🪑 Tư thế gõ phím tốt:\n\nNgồi:\n• Chân đặt thẳng trên sàn\n• Lưng thẳng tựa vào ghế\n• Đùi song song với mặt đất\n\nCánh tay & cổ tay:\n• Khuỷu tay góc 90°\n• Cổ tay thẳng (không cong lên/xuống)\n• Tay nâng nhẹ trên bàn phím\n• Không tựa cổ tay khi gõ\n\nMàn hình:\n• Đỉnh màn hình ngang tầm mắt\n• Cách mắt 20-26 inch\n• Nhìn hơi chếch xuống (10-20°)\n\nNghỉ ngơi:\n• 20-20-20: Mỗi 20 phút, nhìn xa 20 feet trong 20 giây\n• Nghỉ 5 phút mỗi giờ\n• Giãn cơ tay và cổ tay thường xuyên";
    }
    
    if (input.includes('practice') || input.includes('exercise') || input.includes('drill') || input.includes('luyện') || input.includes('tập')) {
      return "📚 Chiến lược luyện tập hiệu quả:\n\nThói quen hàng ngày (15-20 phút):\n1. Khởi động (2-3 phút): Gõ bảng chữ cái, số\n2. Luyện chính xác (5-7 phút): Tập trung vào vùng yếu\n3. Luyện tốc độ (5-7 phút): Gõ ở nhịp thoải mái\n4. Hạ nhiệt (2-3 phút): Gõ chậm, kỹ càng\n\nTài liệu luyện tập:\n• Bắt đầu với từ phổ biến\n• Tiếp tục với câu và đoạn văn\n• Dùng sách bạn yêu thích (chế độ sách của chúng tôi!)\n• Thử gõ code nếu bạn là lập trình viên\n\nMẹo chuyên sâu:\n• Chất lượng hơn số lượng\n• Theo dõi tiến bộ với WPM và độ chính xác\n• Đặt mục tiêu thực tế (tăng 5 WPM mỗi tháng)\n• Giữ thói quen đều đặn";
    }
    
    if (input.includes('book') || input.includes('reading') || input.includes('literature') || input.includes('sách') || input.includes('đọc')) {
      return "📖 Lợi ích luyện gõ với sách:\n\nVì sao hiệu quả:\n• Học theo ngữ cảnh - Câu thật thay vì từ rời rạc\n• Mở rộng từ vựng - Gặp từ mới tự nhiên\n• Phát triển nhịp - Dòng văn tự nhiên hơn\n• Hấp dẫn - Thú vị hơn nội dung máy móc\n\nTính năng luyện sách của chúng tôi:\n• Văn học kinh điển từ Project Gutenberg\n• Tiến độ theo chương\n• Theo dõi tiến độ cả sách\n• Nhiều thể loại để chọn\n\nKhuyến nghị: Bắt đầu với sách bạn đã đọc - nội dung quen thuộc giúp bạn tập trung vào kỹ thuật gõ!";
    }
    
    // Default helpful response
    return "🤔 Tôi hiểu bạn đang hỏi về gõ phím! Dưới đây là một số mẹo nhanh:\n\n• Luyện tập đều đặn - Dù 10 phút mỗi ngày cũng có ích\n• Tập trung vào độ chính xác - Tốc độ sẽ theo sau tự nhiên\n• Dùng kỹ thuật đúng - Đủ 10 ngón, tư thế chuẩn\n• Nghỉ ngơi - Ngăn ngừa mệt mỏi và chấn thương\n\nBạn có thể cho tôi biết cụ thể hơn bạn muốn trợ giúp về điều gì không? Tôi có thể cung cấp hướng dẫn chi tiết về:\n\n✅ Tăng tốc độ\n✅ Mẹo chính xác\n✅ Đặt ngón tay\n✅ Ergonomics & sức khỏe\n✅ Chiến lược luyện tập\n✅ Giải quyết vấn đề cụ thể";
  };

  const handleKeyPress = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      void sendMessage();
    }
  };

  if (!isOpen) {
    return (
      <button
        onClick={onToggle}
        className="fixed bottom-4 right-4 bg-blue-600 hover:bg-blue-700 text-white p-3 rounded-full shadow-lg transition-all duration-200 hover:scale-110 z-50"
        aria-label="Mở trợ lý gõ phím"
        title="Mở trợ lý gõ phím"
      >
        <Bot className="w-6 h-6" />
      </button>
    );
  }

  return (
    <div className={`fixed bottom-4 left-4 right-4 w-auto bg-white dark:bg-gray-800 rounded-lg shadow-2xl border border-gray-200 dark:border-gray-700 z-50 transition-all duration-300 sm:left-auto sm:w-96 ${
      isMinimized ? 'h-14' : 'h-[min(32rem,calc(100vh-2rem))]'
    }`}>
      {/* Header */}
      <div className="flex items-center justify-between p-4 border-b border-gray-200 dark:border-gray-700">
        <div className="flex items-center space-x-2">
          <div className="relative">
            <Bot className="w-5 h-5 text-blue-600" />
            <div className="absolute -top-1 -right-1 w-3 h-3 bg-green-500 rounded-full border-2 border-white dark:border-gray-800"></div>
          </div>
          <div>
            <h3 className="font-semibold text-gray-900 dark:text-white">Trợ lý gõ phím</h3>
            {!isMinimized && <p className="text-xs text-gray-500">Trợ lý cục bộ</p>}
          </div>
        </div>
        <div className="flex items-center space-x-1">
          <button
            onClick={() => setIsMinimized(!isMinimized)}
            className="p-1 hover:bg-gray-100 dark:hover:bg-gray-700 rounded"
            aria-label={isMinimized ? 'Mở rộng trợ lý gõ phím' : 'Thu nhỏ trợ lý gõ phím'}
          >
            {isMinimized ? <Maximize2 className="w-4 h-4" /> : <Minimize2 className="w-4 h-4" />}
          </button>
          <button
            onClick={onToggle}
            className="p-1 hover:bg-gray-100 dark:hover:bg-gray-700 rounded"
            aria-label="Đóng trợ lý gõ phím"
          >
            <X className="w-4 h-4" />
          </button>
        </div>
      </div>

      {!isMinimized && (
        <>
          {/* Messages */}
          <div className="flex-1 overflow-y-auto p-4 space-y-4 h-64">
            {messages.map((message) => (
              <div
                key={message.id}
                className={`flex ${message.role === 'user' ? 'justify-end' : 'justify-start'}`}
              >
                <div className={`flex items-start space-x-2 max-w-[80%] ${
                  message.role === 'user' ? 'flex-row-reverse space-x-reverse' : ''
                }`}>
                  <div className={`flex-shrink-0 w-6 h-6 rounded-full flex items-center justify-center ${
                    message.role === 'user' 
                      ? 'bg-blue-600 text-white' 
                      : 'bg-gray-200 dark:bg-gray-700'
                  }`}>
                    {message.role === 'user' ? (
                      <User className="w-3 h-3" />
                    ) : (
                      <Bot className="w-3 h-3 text-blue-600" />
                    )}
                  </div>
                  <div className={`rounded-lg p-3 ${
                    message.role === 'user'
                      ? 'bg-blue-600 text-white'
                      : 'bg-gray-100 dark:bg-gray-700 text-gray-900 dark:text-white'
                  }`}>
                    <div className="text-sm whitespace-pre-wrap leading-relaxed">
                      {message.role === 'assistant' ? formatAssistantContent(message.content) : message.content}
                    </div>
                    <div className={`text-xs mt-1 opacity-70 ${
                      message.role === 'user' ? 'text-blue-100' : 'text-gray-500'
                    }`}>
                      {message.timestamp.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                    </div>
                  </div>
                </div>
              </div>
            ))}
            
            {isLoading && (
              <div className="flex justify-start">
                <div className="flex items-start space-x-2">
                  <div className="flex-shrink-0 w-6 h-6 rounded-full bg-gray-200 dark:bg-gray-700 flex items-center justify-center">
                    <Bot className="w-3 h-3 text-blue-600" />
                  </div>
                  <div className="bg-gray-100 dark:bg-gray-700 rounded-lg p-3">
                    <div className="flex items-center space-x-2">
                      <Loader className="w-4 h-4 animate-spin text-blue-600" />
                      <span className="text-sm text-gray-600 dark:text-gray-400">Đang suy nghĩ...</span>
                    </div>
                  </div>
                </div>
              </div>
            )}
            <div ref={messagesEndRef} />
          </div>

          {/* Quick Suggestions */}
          {messages.length === 1 && (
            <div className="px-4 pb-2">
              <div className="text-xs text-gray-500 mb-2">Câu hỏi nhanh:</div>
              <div className="flex flex-wrap gap-1">
                {quickSuggestions.slice(0, 3).map((suggestion, index) => (
                  <button
                    key={index}
                    onClick={() => void sendMessage(suggestion)}
                    disabled={isLoading}
                    className="text-xs bg-blue-50 dark:bg-blue-900/20 text-blue-700 dark:text-blue-300 px-2 py-1 rounded hover:bg-blue-100 dark:hover:bg-blue-900/40 transition-colors"
                  >
                    {suggestion}
                  </button>
                ))}
              </div>
            </div>
          )}

          {/* Input */}
          <div className="p-4 border-t border-gray-200 dark:border-gray-700">
            <div className="flex items-end space-x-2">
              <textarea
                ref={inputRef}
                value={inputMessage}
                onChange={(e) => setInputMessage(e.target.value)}
                onKeyDown={handleKeyPress}
                placeholder="Hỏi tôi về gõ phím..."
                className="flex-1 resize-none border border-gray-300 dark:border-gray-600 rounded-lg px-3 py-2 text-sm bg-white dark:bg-gray-800 text-gray-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-blue-500 max-h-20"
                rows={1}
                disabled={isLoading}
                aria-label="Nhập câu hỏi cho trợ lý gõ phím"
              />
              <button
                onClick={() => void sendMessage()}
                disabled={!inputMessage.trim() || isLoading}
                className="p-2 bg-blue-600 text-white rounded-lg hover:bg-blue-700 disabled:opacity-50 disabled:cursor-not-allowed transition-colors"
                aria-label="Gửi câu hỏi cho trợ lý gõ phím"
              >
                <Send className="w-4 h-4" />
              </button>
            </div>
            <div className="flex items-center justify-between mt-2 text-xs text-gray-500">
              <span>Nhấn Enter để gửi, Shift+Enter để xuống dòng</span>
              <div className="flex items-center space-x-1">
                <Zap className="w-3 h-3" />
                <span>Phản hồi cục bộ</span>
              </div>
            </div>
          </div>
        </>
      )}
    </div>
  );
};

export default AIAssistant;
