// Nội dung bài luyện. Phần đầu chuyển từ bản web cũ; từ bản 1.1.0 thêm câu, đoạn, từ do TsuMIND soạn.
// Mỗi loại, mỗi mức là một danh sách mẩu; app xáo thứ tự khi ra bài. Tệp này là nguồn sự thật: sửa trực tiếp ở đây.
library;

const vanBanLuyen = <String, Map<String, List<String>>>{
  'words': {
    'beginner': [
      'tôi bạn nhà sách học đi về và với cho từ này hôm nay bàn tay mắt nhìn gõ phím đúng chậm chắc mẹ cha anh chị em ông bà ăn cơm uống nước cây hoa lá sông núi trời mưa nắng gió xanh đỏ vàng trắng đen lớn nhỏ cao thấp vui buồn yêu thương chơi đọc viết nghe nói hát cười chạy nhảy ngủ sáng trưa chiều tối ngày đêm một hai ba bốn năm sáu bảy tám chín mười xe đạp thuyền cá gà vịt mèo chó trường lớp thầy cô bút vở',
    ],
    'intermediate': [
      'luyện tập thói quen chính xác tốc độ bàn phím màn hình công việc kỹ năng tiến bộ đều đặn tập trung gia đình bạn bè quê hương đồng ruộng cánh diều con đường thành phố buổi sáng hoàng hôn khu vườn trái cây món ăn du lịch hành trình câu chuyện kỷ niệm sức khỏe thể thao âm nhạc bức tranh thời tiết mùa xuân mùa hè mùa thu mùa đông thư viện quyển sách bài học giáo viên học sinh máy tính điện thoại tin nhắn cuộc họp kế hoạch mục tiêu kết quả câu hỏi câu trả lời',
    ],
    'advanced': [
      'phản xạ linh hoạt chuyên nghiệp hiệu suất chiến lược phân tích nhịp điệu tối ưu trải nghiệm bền vững nghiên cứu phát triển sáng tạo truyền thống văn hóa kiến trúc môi trường khí hậu sinh thái nguồn lực hợp tác trách nhiệm quyết định thương lượng thuyết trình khảo sát thống kê dự báo rủi ro cơ hội đầu tư thị trường khách hàng dịch vụ chất lượng quy trình tiêu chuẩn kiểm định đổi mới thích nghi kiên trì khuyến khích truyền cảm hứng',
    ],
    'professional': [
      'công thái học chuyển động đồng bộ hóa hiệu chỉnh thao tác chuyên sâu năng suất ổn định phản hồi tức thời cơ sở dữ liệu hạ tầng kỹ thuật tự động hóa thuật toán mã hóa xác thực phân quyền giám sát vận hành triển khai khôi phục dự phòng tương thích khả dụng truy vấn chỉ mục bộ nhớ đệm luồng xử lý giao thức chứng thực kiểm toán tuân thủ hợp đồng điều khoản nghiệm thu quyết toán khấu hao thanh khoản biên lợi nhuận nghị quyết thẩm quyền',
    ],
  },
  'sentences': {
    'beginner': [
      'Học gõ phím bắt đầu từ những câu ngắn và rõ ràng.',
      'Bạn nên đặt tay đúng vị trí trước khi tăng tốc.',
      'Mỗi ngày luyện một chút sẽ giúp ngón tay quen dần.',
      'Buổi sáng mẹ nấu cháo cho cả nhà.',
      'Con mèo nằm ngủ bên cửa sổ.',
      'Hôm nay trời xanh và gió rất mát.',
      'Em bé cười vang khi thấy cánh diều.',
      'Ông kể chuyện ngày xưa cho các cháu nghe.',
      'Chiều nay chúng tôi đạp xe ra bờ sông.',
      'Cô giáo viết chữ rất đẹp trên bảng.',
      'Tôi thích uống nước dừa khi trời nóng.',
      'Đàn vịt bơi thành hàng trên mặt ao.',
      'Bạn Lan mượn tôi một quyển sách hay.',
      'Mưa tạnh rồi, sân nhà còn ướt.',
      'Ba trồng thêm hai cây xoài sau vườn.',
      'Tối đến, cả nhà quây quần bên mâm cơm.',
    ],
    'intermediate': [
      'Việc học gõ phím nhanh đòi hỏi luyện tập đều đặn và kiên nhẫn.',
      'Công nghệ đã thay đổi cách chúng ta giao tiếp với nhau.',
      'Nhiều người thích đọc sách vào thời gian rảnh.',
      'Núi Cấm là ngọn núi cao nhất đồng bằng sông Cửu Long.',
      'Mùa nước nổi mang phù sa về cho những cánh đồng An Giang.',
      'Chợ nổi họp từ lúc trời còn chưa sáng rõ.',
      'Hàng thốt nốt đứng nghiêng bóng trên ruộng lúa chín vàng.',
      'Một ly nước ấm buổi sáng giúp cơ thể tỉnh táo hơn.',
      'Đi bộ ba mươi phút mỗi ngày là thói quen tốt cho tim mạch.',
      'Trước khi đi ngủ, hãy cất điện thoại ra xa giường.',
      'Chuyến tàu đêm chạy dọc bờ biển miền Trung.',
      'Bà ngoại gói bánh tét khéo đến mức chiếc nào cũng đều nhau.',
      'Muốn nhớ lâu, bạn hãy tự kể lại điều vừa học bằng lời của mình.',
      'Khu vườn nhỏ sau nhà là nơi yên tĩnh nhất trong ngày.',
      'Chúng tôi hẹn gặp nhau ở quán cà phê gần thư viện.',
      'Tiếng ve báo hiệu một mùa hè nữa lại bắt đầu.',
    ],
    'advanced': [
      'Kỹ năng gõ phím tốt giúp bạn làm việc tập trung hơn, giảm thời gian sửa lỗi và giữ nhịp suy nghĩ ổn định khi viết.',
      'Hãy ưu tiên độ chính xác trước, tốc độ sẽ tăng lên tự nhiên.',
      'Nghề dệt thổ cẩm được truyền từ mẹ sang con gái, qua từng sợi chỉ và từng khung cửi.',
      'Rừng tràm Trà Sư mùa nước nổi phủ kín bèo xanh, thuyền đi tới đâu, mặt nước khép lại tới đó.',
      'Khi tranh luận, người biết lắng nghe thường học được nhiều hơn người chỉ chờ tới lượt nói.',
      'Một bản kế hoạch tốt không cần dài; nó cần rõ việc nào làm trước, ai chịu trách nhiệm và khi nào xong.',
      'Âm nhạc không lời giúp nhiều người tập trung, nhưng cũng có người chỉ làm việc tốt trong im lặng.',
      'Đọc chậm một cuốn sách hay đôi khi có ích hơn đọc lướt mười cuốn.',
      'Biến đổi khí hậu làm nước mặn lấn sâu vào đất liền, buộc nông dân phải đổi giống lúa và lịch gieo trồng.',
      'Sai lầm chỉ thật sự uổng phí khi ta không chịu tìm hiểu vì sao nó xảy ra.',
      'Tấm bản đồ cũ ghi lại những con kênh, bến chợ và lối mòn nay đã đổi khác.',
      'Nếu mỗi ngày tiến bộ một chút, sau một năm bạn sẽ ngạc nhiên khi nhìn lại.',
    ],
    'professional': [
      'Người gõ phím chuyên nghiệp cần duy trì nhịp tay ổn định, kiểm soát lỗi nhỏ và nghỉ ngắn đúng lúc để tránh mỏi cổ tay.',
      'Mục tiêu không chỉ là nhanh, mà còn là bền, chính xác và thoải mái.',
      'Biên bản cuộc họp ngày 15/3 ghi nhận 12 ý kiến, trong đó 9 ý kiến đồng thuận và 3 ý kiến đề nghị bổ sung số liệu.',
      'Theo điều 4, khoản 2 của hợp đồng, bên B bàn giao sản phẩm trong vòng 30 ngày kể từ ngày nhận tạm ứng.',
      'Báo cáo quý II cho thấy doanh thu tăng 8,5% so với cùng kỳ, còn chi phí vận hành giảm nhẹ nhờ tự động hóa.',
      'Trước khi triển khai, nhóm kỹ thuật phải sao lưu dữ liệu, kiểm tra bản khôi phục và thông báo thời gian gián đoạn dự kiến.',
      'Kính gửi quý khách, chúng tôi đã nhận được yêu cầu và sẽ phản hồi chậm nhất vào 17 giờ hôm nay.',
      'Kết quả thử nghiệm chỉ có giá trị khi điều kiện đo được ghi lại đầy đủ: thiết bị, phiên bản, thời điểm và số lần lặp.',
      'Hệ thống ghi nhận 3 lần đăng nhập thất bại liên tiếp; tài khoản được tạm khóa 15 phút để bảo vệ dữ liệu.',
      'Hội đồng thống nhất nghiệm thu giai đoạn 1, đồng thời đề nghị rà soát lại phần dự toán trước ngày 30/6.',
      'Nguyên nhân sự cố là chứng thư số hết hạn lúc 0 giờ, trong khi cảnh báo chỉ gửi tới một hộp thư không còn ai theo dõi.',
      'Đề nghị các đơn vị gửi số liệu về phòng tổng hợp trước 11 giờ 30, ghi rõ người lập, người duyệt và nguồn trích dẫn.',
    ],
  },
  'paragraphs': {
    'beginner': [
      'Gõ phím là kỹ năng nền tảng cho học tập và công việc. Khi bắt đầu, hãy đặt các ngón tay lên hàng chính và nhìn vào màn hình thay vì nhìn xuống bàn phím. Tập chậm giúp bạn nhớ vị trí phím tốt hơn. Khi độ chính xác ổn định, tốc độ sẽ tăng dần theo thời gian.',
      'Nhà tôi ở cạnh một con sông nhỏ. Buổi sáng, thuyền chở rau đi qua rất sớm. Tôi thường ra bến ngồi xem nước chảy. Có hôm, chú lái thuyền cho tôi một trái dưa hấu thật to.',
      'Cuối tuần, cả nhà tôi cùng dọn vườn. Ba tỉa cành, mẹ nhổ cỏ, còn tôi tưới nước cho luống cải. Làm xong, ai cũng mệt nhưng rất vui. Bữa trưa hôm đó ăn món gì cũng thấy ngon.',
      'Chú chim sáo đậu trên ngọn cây thốt nốt. Nó nghiêng đầu nhìn xuống ruộng rồi cất tiếng hót. Gió thổi, lúa chín lượn như sóng. Một lát sau, chim vỗ cánh bay về phía núi.',
    ],
    'intermediate': [
      'Một buổi luyện tập hiệu quả không cần kéo dài quá lâu. Bạn có thể dành mười lăm phút mỗi ngày để luyện câu ngắn, đoạn văn và các phím thường sai. Điều quan trọng là giữ tư thế thoải mái, không gồng vai và kiểm tra lại nhịp gõ của mình sau mỗi bài.',
      'Muốn lên đỉnh Núi Cấm, bạn có thể đi cáp treo hoặc theo con đường quanh co giữa rừng. Càng lên cao, không khí càng mát. Từ trên đỉnh nhìn xuống, ruộng lúa chia thành từng ô xanh vàng như một tấm vải ghép. Nhiều người ở lại đến chiều chỉ để ngắm mây trôi ngang sườn núi.',
      'Mỗi mùa trong năm có một món ăn riêng của nó. Mùa nước nổi có cá linh nấu với bông điên điển, mùa khô có đường thốt nốt mới ra lò còn ấm. Người quê tôi không cần xem lịch, chỉ cần nhìn mâm cơm là biết đang mùa nào.',
      'Đọc sách trước khi ngủ là thói quen tôi giữ từ nhỏ. Ngày bận rộn nhất, tôi vẫn đọc được vài trang. Có những cuốn đọc lại nhiều lần mà lần nào cũng thấy điều mới. Có lẽ cuốn sách không đổi, chỉ có người đọc là lớn lên.',
    ],
    'advanced': [
      'Khi kỹ năng đã ổn định, bạn nên luyện với nhiều loại nội dung khác nhau để tay quen với nhịp ngôn ngữ tự nhiên. Đoạn văn dài giúp cải thiện sự bền bỉ, còn nội dung kỹ thuật giúp rèn phản xạ với dấu câu, số và ký tự đặc biệt. Kết quả tốt nhất thường đến từ sự cân bằng giữa tốc độ, độ chính xác và khả năng duy trì nhịp đều.',
      'Kênh Vĩnh Tế được đào bằng sức người trong nhiều năm, giữa một vùng đất còn hoang vu. Con kênh đưa nước ngọt về rửa phèn cho cánh đồng và mở lối cho ghe thuyền đi lại. Ngày nay, ít ai còn nhớ mỗi mét kênh từng đổi bằng bao nhiêu công sức. Nhưng nếu đứng trên bờ một chiều lộng gió, ta vẫn cảm được sự bền bỉ của những người mở đất.',
      'Trí nhớ không phải là chiếc kho cất đồ, mà giống một con đường mòn trong rừng: càng đi nhiều, lối càng rõ. Vì vậy, học một lần thật lâu thường không hiệu quả bằng ôn lại nhiều lần, mỗi lần một chút. Khoảng nghỉ giữa hai lần ôn cũng quan trọng, bởi chính lúc cố nhớ lại điều sắp quên, ta mới nhớ nó chắc hơn.',
    ],
    'professional': [
      'Trong môi trường làm việc chuyên nghiệp, gõ phím nhanh chỉ có giá trị khi đi cùng độ chính xác cao và khả năng duy trì năng lượng trong nhiều phiên liên tiếp. Người luyện tốt biết khi nào cần tăng tốc, khi nào cần chậm lại để giữ chất lượng. Theo dõi WPM, độ chính xác và số lỗi sau mỗi phiên giúp bạn nhận ra xu hướng thật thay vì chỉ nhìn vào một kết quả đơn lẻ.',
      'Một sự cố hiếm khi có một nguyên nhân duy nhất. Khi phân tích, hãy ghi lại trình tự thời gian trước, rồi mới bàn tới nguyên nhân; nếu làm ngược lại, nhóm rất dễ chọn dữ kiện để bảo vệ kết luận có sẵn. Biên bản nên nêu rõ: điều gì đã xảy ra, vì sao cơ chế bảo vệ không chặn được, và 2 hoặc 3 việc cụ thể sẽ làm, kèm người phụ trách và thời hạn. Mục đích là sửa hệ thống, không phải tìm người để trách.',
      'Bản hợp đồng rõ ràng giúp cả hai bên yên tâm hơn là đề phòng lẫn nhau. Phạm vi công việc cần mô tả bằng kết quả đo được, thay vì những từ chung chung như "đầy đủ" hay "kịp thời". Lịch thanh toán nên gắn với từng mốc nghiệm thu: 30% khi ký, 40% khi bàn giao bản thử, 30% còn lại sau khi vận hành ổn định 60 ngày. Mọi thay đổi đều phải lập phụ lục, có chữ ký của người đủ thẩm quyền.',
    ],
  },
  'code': {
    'beginner': [
      'function greet(name) {\n  return "Xin chào, " + name + "!";\n}\n\nconst message = greet("Luyện Gõ Phím");\nconsole.log(message);',
      'const names = ["An", "Binh", "Chi"];\nfor (const name of names) {\n  console.log("Hello, " + name);\n}',
      'let total = 0;\nfor (let i = 1; i <= 10; i++) {\n  total += i;\n}\nconsole.log(total);',
    ],
    'intermediate': [
      'const lessons = ["home row", "accuracy", "speed"];\n\nfor (const lesson of lessons) {\n  console.log(`Practice: \${lesson}`);\n}\n\nconst score = {\n  wpm: 52,\n  accuracy: 97,\n};',
      'def average(scores):\n    if not scores:\n        return 0\n    return sum(scores) / len(scores)\n\nprint(average([7, 8, 9]))',
      'SELECT name, COUNT(id) AS visits\nFROM guests\nWHERE city = "An Giang"\nGROUP BY name\nORDER BY visits DESC;',
    ],
    'advanced': [
      'type TestResult = {\n  wpm: number;\n  accuracy: number;\n  errors: number;\n};\n\nfunction summarize(results: TestResult[]) {\n  const best = Math.max(...results.map((item) => item.wpm));\n  const averageAccuracy =\n    results.reduce((sum, item) => sum + item.accuracy, 0) / results.length;\n\n  return { best, averageAccuracy };\n}',
      'Future<List<String>> loadNames(Uri url) async {\n  final response = await client.get(url);\n  if (response.statusCode != 200) {\n    throw StateError("HTTP error");\n  }\n  return parse(response.body);\n}',
    ],
    'professional': [
      'interface PracticeSession {\n  id: string;\n  source: "test" | "book";\n  startedAt: string;\n  result: {\n    wpm: number;\n    accuracy: number;\n    consistency: number;\n  };\n}\n\nconst rankSessions = (sessions: PracticeSession[]) =>\n  [...sessions].sort((a, b) => {\n    if (b.result.wpm !== a.result.wpm) return b.result.wpm - a.result.wpm;\n    return b.result.accuracy - a.result.accuracy;\n  });',
      'func worker(id int, jobs <-chan int, results chan<- int) {\n  for j := range jobs {\n    time.Sleep(100 * time.Millisecond)\n    results <- j * 2\n  }\n}',
    ],
  },
};

class Sach {
  const Sach({required this.id, required this.ten, required this.tacGia, required this.moTa, required this.chuong});
  final String id;
  final String ten;
  final String tacGia;
  final String moTa;
  final List<(String, String)> chuong;
}

const dsSach = <Sach>[
  Sach(
    id: 'austen-pride',
    ten: 'Pride and Prejudice',
    tacGia: 'Jane Austen',
    moTa: 'Luyện nhịp câu dài, hội thoại trang nhã và dấu câu trong văn học kinh điển.',
    chuong: [
      ('First Impressions', 'It is a truth universally acknowledged that a single man in possession of a good fortune must be in want of a wife. However little known the feelings or views of such a man may be, this truth is so well fixed in the minds of the surrounding families.'),
      ('A Lively Mind', 'Elizabeth listened with attention, but her own judgment remained awake. She valued kindness, wit, and steady character more than a proud manner or a fashionable opinion. Every conversation became a small exercise in patience and observation.'),
    ],
  ),
  Sach(
    id: 'sherlock-observation',
    ten: 'Sherlock Holmes',
    tacGia: 'Arthur Conan Doyle',
    moTa: 'Rèn tốc độ với câu ngắn, nhịp trinh thám và nhiều dấu câu.',
    chuong: [
      ('The Method', 'You see, but you do not observe. The distinction is clear. A trained mind notices the small marks on a sleeve, the dust on a shoe, and the hesitation before an answer. From these details, a larger story begins to appear.'),
      ('At Baker Street', 'The room was quiet except for the ticking clock and the scratch of a pen. Holmes leaned back, closed his eyes, and arranged the facts in order. Nothing was too small if it helped explain the pattern.'),
    ],
  ),
  Sach(
    id: 'typing-handbook',
    ten: 'Sổ tay luyện gõ phím',
    tacGia: 'TsuMIND',
    moTa: 'Nội dung tiếng Việt tập trung vào tư thế, độ chính xác và nhịp luyện tập.',
    chuong: [
      ('Tư thế ổn định', 'Hãy ngồi thẳng lưng, thả lỏng vai và giữ cổ tay ở vị trí tự nhiên. Khi tay không bị căng, các ngón sẽ di chuyển nhẹ hơn và ít mắc lỗi hơn. Một tư thế tốt giúp bạn luyện tập lâu hơn mà vẫn giữ được sự tập trung.'),
      ('Độ chính xác trước tốc độ', 'Tốc độ là kết quả của sự chính xác được lặp lại nhiều lần. Nếu bạn vội vàng ngay từ đầu, lỗi sai sẽ trở thành thói quen. Hãy gõ chậm, đọc trước cụm từ tiếp theo và giữ nhịp đều qua từng câu.'),
      ('Theo dõi tiến bộ', 'Sau mỗi phiên luyện tập, hãy xem lại WPM, độ chính xác và số lỗi. Một kết quả thấp không phải là thất bại nếu bạn hiểu được nguyên nhân. Tiến bộ thật thường đến từ những điều chỉnh nhỏ nhưng đều đặn.'),
    ],
  ),
  Sach(
    id: 'tech-notes',
    ten: 'Ghi chú công nghệ',
    tacGia: 'TsuMIND',
    moTa: 'Đoạn văn kỹ thuật giúp luyện ký tự, nhịp câu hiện đại và thuật ngữ thông dụng.',
    chuong: [
      ('Thiết kế giao diện', 'Một giao diện tốt cần rõ ràng, phản hồi nhanh và giữ được sự nhất quán giữa các màn hình. Người dùng nên hiểu ngay hành động tiếp theo mà không phải đoán. Khi dữ liệu được lưu cục bộ, trạng thái cần minh bạch và dễ kiểm tra.'),
      ('Luồng dữ liệu offline', 'Ứng dụng offline nên hạn chế phụ thuộc vào máy chủ bên ngoài. Nội dung luyện tập, lịch sử kết quả và tiến trình đọc có thể được lưu trên thiết bị. Cách làm này giúp trải nghiệm ổn định ngay cả khi không có kết nối mạng.'),
    ],
  ),
];
