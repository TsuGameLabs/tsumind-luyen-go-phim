import React from 'react';

const Footer: React.FC = () => {
  return (
    <footer className="border-t border-gray-200 bg-white text-gray-500 dark:border-gray-800 dark:bg-gray-900 dark:text-gray-400">
      <div className="container mx-auto flex flex-col gap-1 px-4 py-6 text-center text-sm sm:flex-row sm:items-center sm:justify-between sm:text-left">
        <p>© 2025 Luyện Gõ Phím.</p>
        <p>Đơn vị sở hữu: UBND xã Núi Cấm.</p>
        <p>Dữ liệu luyện tập được lưu cục bộ trên thiết bị này.</p>
      </div>
    </footer>
  );
};

export default Footer;
