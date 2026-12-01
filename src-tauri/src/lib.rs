//! Vỏ máy tính (Tauri 2) cho Luyện Gõ Phím: nạp nguyên bản build web `../web`, không thêm lệnh IPC nào.
//! Liên kết ra ngoài (trang chủ TsuMIND, chân trang...) mở bằng trình duyệt hệ thống, không mở trong cửa sổ game.

use tauri::webview::{NewWindowResponse, WebviewWindowBuilder};
use tauri::{WebviewUrl, Wry};
use tauri_plugin_opener::OpenerExt;
use url::Url;

/// Trang nội bộ của app: giao thức tài sản của Tauri (`tauri://localhost` trên Linux/macOS,
/// `http(s)://tauri.localhost` trên Windows) hoặc máy chủ dev khi chạy `tauri dev`.
fn la_noi_bo(u: &Url) -> bool {
    match u.scheme() {
        "tauri" | "asset" => true,
        "http" | "https" => matches!(u.host_str(), Some("tauri.localhost") | Some("localhost") | Some("127.0.0.1")),
        _ => false,
    }
}

/// Chỉ giao cho trình duyệt hệ thống các liên kết http(s) và mailto; mọi giao thức khác bị bỏ.
fn mo_ngoai(app: &tauri::AppHandle<Wry>, u: &Url) {
    if matches!(u.scheme(), "http" | "https" | "mailto") {
        let _ = app.opener().open_url(u.as_str(), None::<&str>);
    }
}

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
    tauri::Builder::default()
        .plugin(tauri_plugin_opener::init())
        .setup(|app| {
            let h1 = app.handle().clone();
            let h2 = app.handle().clone();
            WebviewWindowBuilder::new(app, "main", WebviewUrl::App("/".into()))
                .title("Luyện Gõ Phím")
                .inner_size(1280.0, 800.0)
                .min_inner_size(900.0, 600.0)
                .center()
                .on_navigation(move |u| {
                    if la_noi_bo(u) {
                        return true;
                    }
                    mo_ngoai(&h1, u);
                    false
                })
                .on_new_window(move |u, _features| {
                    mo_ngoai(&h2, &u);
                    NewWindowResponse::Deny
                })
                .build()?;
            Ok(())
        })
        .run(tauri::generate_context!())
        .expect("không khởi động được Luyện Gõ Phím");
}
