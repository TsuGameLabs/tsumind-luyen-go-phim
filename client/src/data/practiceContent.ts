export type Difficulty = 'beginner' | 'intermediate' | 'advanced' | 'professional';
export type TestType = 'words' | 'sentences' | 'paragraphs' | 'code';

export const DIFFICULTY_LABELS: Record<Difficulty, string> = {
  beginner: 'Người mới bắt đầu',
  intermediate: 'Trung cấp',
  advanced: 'Nâng cao',
  professional: 'Chuyên nghiệp',
};

export const TEST_TYPE_LABELS: Record<TestType, string> = {
  words: 'Từ',
  sentences: 'Câu',
  paragraphs: 'Đoạn văn',
  code: 'Code',
};

const PRACTICE_TEXTS: Record<TestType, Record<Difficulty, string>> = {
  words: {
    beginner: 'tôi bạn nhà sách học đi về và với cho từ này hôm nay bàn tay mắt nhìn gõ phím đúng chậm chắc',
    intermediate: 'luyện tập thói quen chính xác tốc độ bàn phím màn hình công việc kỹ năng tiến bộ đều đặn tập trung',
    advanced: 'phản xạ linh hoạt chuyên nghiệp hiệu suất chiến lược phân tích nhịp điệu tối ưu trải nghiệm bền vững',
    professional: 'công thái học chuyển động đồng bộ hóa hiệu chỉnh thao tác chuyên sâu năng suất ổn định phản hồi tức thời',
  },
  sentences: {
    beginner:
      'Học gõ phím bắt đầu từ những câu ngắn và rõ ràng. Bạn nên đặt tay đúng vị trí trước khi tăng tốc. Mỗi ngày luyện một chút sẽ giúp ngón tay quen dần.',
    intermediate:
      'Việc học gõ phím nhanh đòi hỏi luyện tập đều đặn và kiên nhẫn. Công nghệ đã thay đổi cách chúng ta giao tiếp với nhau. Nhiều người thích đọc sách vào thời gian rảnh.',
    advanced:
      'Kỹ năng gõ phím tốt giúp bạn làm việc tập trung hơn, giảm thời gian sửa lỗi và giữ nhịp suy nghĩ ổn định khi viết. Hãy ưu tiên độ chính xác trước, tốc độ sẽ tăng lên tự nhiên.',
    professional:
      'Người gõ phím chuyên nghiệp cần duy trì nhịp tay ổn định, kiểm soát lỗi nhỏ và nghỉ ngắn đúng lúc để tránh mỏi cổ tay. Mục tiêu không chỉ là nhanh, mà còn là bền, chính xác và thoải mái.',
  },
  paragraphs: {
    beginner:
      'Gõ phím là kỹ năng nền tảng cho học tập và công việc. Khi bắt đầu, hãy đặt các ngón tay lên hàng chính và nhìn vào màn hình thay vì nhìn xuống bàn phím. Tập chậm giúp bạn nhớ vị trí phím tốt hơn. Khi độ chính xác ổn định, tốc độ sẽ tăng dần theo thời gian.',
    intermediate:
      'Một buổi luyện tập hiệu quả không cần kéo dài quá lâu. Bạn có thể dành mười lăm phút mỗi ngày để luyện câu ngắn, đoạn văn và các phím thường sai. Điều quan trọng là giữ tư thế thoải mái, không gồng vai và kiểm tra lại nhịp gõ của mình sau mỗi bài.',
    advanced:
      'Khi kỹ năng đã ổn định, bạn nên luyện với nhiều loại nội dung khác nhau để tay quen với nhịp ngôn ngữ tự nhiên. Đoạn văn dài giúp cải thiện sự bền bỉ, còn nội dung kỹ thuật giúp rèn phản xạ với dấu câu, số và ký tự đặc biệt. Kết quả tốt nhất thường đến từ sự cân bằng giữa tốc độ, độ chính xác và khả năng duy trì nhịp đều.',
    professional:
      'Trong môi trường làm việc chuyên nghiệp, gõ phím nhanh chỉ có giá trị khi đi cùng độ chính xác cao và khả năng duy trì năng lượng trong nhiều phiên liên tiếp. Người luyện tốt biết khi nào cần tăng tốc, khi nào cần chậm lại để giữ chất lượng. Theo dõi WPM, độ chính xác và số lỗi sau mỗi phiên giúp bạn nhận ra xu hướng thật thay vì chỉ nhìn vào một kết quả đơn lẻ.',
  },
  code: {
    beginner: `function greet(name) {
  return "Xin chào, " + name + "!";
}

const message = greet("Luyện Gõ Phím");
console.log(message);`,
    intermediate: `const lessons = ["home row", "accuracy", "speed"];

for (const lesson of lessons) {
  console.log(\`Practice: \${lesson}\`);
}

const score = {
  wpm: 52,
  accuracy: 97,
};`,
    advanced: `type TestResult = {
  wpm: number;
  accuracy: number;
  errors: number;
};

function summarize(results: TestResult[]) {
  const best = Math.max(...results.map((item) => item.wpm));
  const averageAccuracy =
    results.reduce((sum, item) => sum + item.accuracy, 0) / results.length;

  return { best, averageAccuracy };
}`,
    professional: `interface PracticeSession {
  id: string;
  source: "test" | "book";
  startedAt: string;
  result: {
    wpm: number;
    accuracy: number;
    consistency: number;
  };
}

const rankSessions = (sessions: PracticeSession[]) =>
  [...sessions].sort((a, b) => {
    if (b.result.wpm !== a.result.wpm) return b.result.wpm - a.result.wpm;
    return b.result.accuracy - a.result.accuracy;
  });`,
  },
};

export const getPracticeText = (testType: TestType, difficulty: Difficulty): string => {
  return PRACTICE_TEXTS[testType][difficulty];
};

export interface OfflineBook {
  id: string;
  title: string;
  author: string;
  description: string;
  subjects: string[];
  chapters: {
    title: string;
    content: string;
  }[];
}

export const OFFLINE_BOOKS: OfflineBook[] = [
  {
    id: 'austen-pride',
    title: 'Pride and Prejudice',
    author: 'Jane Austen',
    description: 'Luyện nhịp câu dài, hội thoại trang nhã và dấu câu trong văn học kinh điển.',
    subjects: ['Văn học kinh điển', 'Hội thoại', 'Tiếng Anh'],
    chapters: [
      {
        title: 'First Impressions',
        content:
          'It is a truth universally acknowledged that a single man in possession of a good fortune must be in want of a wife. However little known the feelings or views of such a man may be, this truth is so well fixed in the minds of the surrounding families.',
      },
      {
        title: 'A Lively Mind',
        content:
          'Elizabeth listened with attention, but her own judgment remained awake. She valued kindness, wit, and steady character more than a proud manner or a fashionable opinion. Every conversation became a small exercise in patience and observation.',
      },
    ],
  },
  {
    id: 'sherlock-observation',
    title: 'Sherlock Holmes',
    author: 'Arthur Conan Doyle',
    description: 'Rèn tốc độ với câu ngắn, nhịp trinh thám và nhiều dấu câu.',
    subjects: ['Trinh thám', 'Quan sát', 'Tiếng Anh'],
    chapters: [
      {
        title: 'The Method',
        content:
          'You see, but you do not observe. The distinction is clear. A trained mind notices the small marks on a sleeve, the dust on a shoe, and the hesitation before an answer. From these details, a larger story begins to appear.',
      },
      {
        title: 'At Baker Street',
        content:
          'The room was quiet except for the ticking clock and the scratch of a pen. Holmes leaned back, closed his eyes, and arranged the facts in order. Nothing was too small if it helped explain the pattern.',
      },
    ],
  },
  {
    id: 'typing-handbook',
    title: 'Sổ tay luyện gõ phím',
    author: 'UBND xã Núi Cấm',
    description: 'Nội dung tiếng Việt tập trung vào tư thế, độ chính xác và nhịp luyện tập.',
    subjects: ['Tiếng Việt', 'Kỹ năng', 'Công thái học'],
    chapters: [
      {
        title: 'Tư thế ổn định',
        content:
          'Hãy ngồi thẳng lưng, thả lỏng vai và giữ cổ tay ở vị trí tự nhiên. Khi tay không bị căng, các ngón sẽ di chuyển nhẹ hơn và ít mắc lỗi hơn. Một tư thế tốt giúp bạn luyện tập lâu hơn mà vẫn giữ được sự tập trung.',
      },
      {
        title: 'Độ chính xác trước tốc độ',
        content:
          'Tốc độ là kết quả của sự chính xác được lặp lại nhiều lần. Nếu bạn vội vàng ngay từ đầu, lỗi sai sẽ trở thành thói quen. Hãy gõ chậm, đọc trước cụm từ tiếp theo và giữ nhịp đều qua từng câu.',
      },
      {
        title: 'Theo dõi tiến bộ',
        content:
          'Sau mỗi phiên luyện tập, hãy xem lại WPM, độ chính xác và số lỗi. Một kết quả thấp không phải là thất bại nếu bạn hiểu được nguyên nhân. Tiến bộ thật thường đến từ những điều chỉnh nhỏ nhưng đều đặn.',
      },
    ],
  },
  {
    id: 'tech-notes',
    title: 'Ghi chú công nghệ',
    author: 'UBND xã Núi Cấm',
    description: 'Đoạn văn kỹ thuật giúp luyện ký tự, nhịp câu hiện đại và thuật ngữ thông dụng.',
    subjects: ['Công nghệ', 'Kỹ thuật', 'Tiếng Việt'],
    chapters: [
      {
        title: 'Thiết kế giao diện',
        content:
          'Một giao diện tốt cần rõ ràng, phản hồi nhanh và giữ được sự nhất quán giữa các màn hình. Người dùng nên hiểu ngay hành động tiếp theo mà không phải đoán. Khi dữ liệu được lưu cục bộ, trạng thái cần minh bạch và dễ kiểm tra.',
      },
      {
        title: 'Luồng dữ liệu offline',
        content:
          'Ứng dụng offline nên hạn chế phụ thuộc vào máy chủ bên ngoài. Nội dung luyện tập, lịch sử kết quả và tiến trình đọc có thể được lưu trên thiết bị. Cách làm này giúp trải nghiệm ổn định ngay cả khi không có kết nối mạng.',
      },
    ],
  },
];
