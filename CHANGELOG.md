# MacVietKey Change Log

##### Version 2.3.4: (26/12/2026) — Kiểm chứng Apple Silicon
- **[TEST]** GitHub Actions chạy trực tiếp trên Apple Silicon (arm64) so sánh 24 chuỗi Telex/VNI/Simple Telex với Intel: mã Unicode đầu ra giống hệt nhau. Lỗi `thêm` thành `thềm` không phụ thuộc kiến trúc CPU; chỉ xảy ra khi có phím `f` phát sinh ngoài ý muốn.
- Bổ sung `tests/test_engine_output.cpp` vào macOS CI để mọi thay đổi sau này bắt buộc giữ kết quả arm64/x86_64 đồng nhất.

##### Version 2.3.3: (20/12/2026) — Phát hành lại
- Phát hành lại nội dung của v2.3.2 với số phiên bản mới (build 60); không thay đổi chức năng.

##### Version 2.3.2: (20/12/2026) — Hướng dẫn gỡ khoá bàn phím ngay trên menu
- **Dòng ⚠ bấm được:** Khi bàn phím bị khoá (Secure Input), bấm dòng ⚠ trên menu MacVietKey để xem cách gỡ và danh sách ứng dụng vừa dùng.
- **Thoát & mở lại ứng dụng gây kẹt:** Nếu một ứng dụng giữ khoá liên tục ≥30 giây trong khi Sếp đang ở ứng dụng khác, dòng ⚠ đổi thành nút "thoát & mở lại" ứng dụng đó (hỏi xác nhận trước, thoát nhẹ như Cmd + Q, không ép tắt).
- **Ghi chú đúng sự thật:** macOS thường báo tên ứng dụng đang đứng trước thay vì ứng dụng thật sự giữ khoá; dòng ⚠ giờ ghi "macOS báo: …" thay vì khẳng định thủ phạm.

##### Version 2.3.1: (14/12/2026) — Nhật ký Secure Input & đính chính chế độ IMK
- **Nhật ký Secure Input:** Ghi chính xác thời điểm Secure Input bật/tắt, ứng dụng đang đứng trước và 8 lần chuyển ứng dụng gần nhất vào `~/Library/Logs/MacVietKey/SecureInput.log` (giữ lại sau khi khởi động lại máy) để truy ra ứng dụng làm kẹt bàn phím.
- **Đính chính chế độ IMK:** Kiểm chứng trên máy thật cho thấy khi Secure Input bật, macOS vô hiệu hoá mọi bộ gõ bên thứ ba (kể cả IMK) và ép về bàn phím ABC, nên IMK **không** vượt được Secure Input. Đổi tên mục menu thành **"Chế độ IMK (bộ gõ hệ thống)"**; cách khắc phục khi bị kẹt vẫn là khoá rồi mở màn hình bằng mật khẩu hoặc khởi động lại máy.
- **Quyền riêng tư:** Gỡ bỏ ghi log từng phím bấm trong `MacVietKeyIM` (chỉ dùng khi chẩn đoán).

##### Version 2.3.0: (14/12/2026) — Thêm chế độ InputMethodKit (IMK) vượt Secure Event Input
- **Chế độ IMK vượt Secure Input (`MacVietKeyIM.app`):** Bổ sung Input Source hệ thống (`com.vuahethong.inputmethod.MacVietKey`) cài tự động vào `~/Library/Input Methods/MacVietKeyIM.app` dùng chung bộ máy tiếng Việt (Telex, VNI, Simple Telex, chính tả, gõ tắt).
- **Tự động chuyển đổi (tuỳ chọn, mặc định tắt):** Đặt `defaults write com.vuahethong.vuaoffice.macvietkey AutoIMKOnSecureInput -bool YES` để MacVietKey tự chuyển sang IMK khi ứng dụng khác giữ kẹt `Secure Event Input` quá 3 giây và tự trả về EventTap khi khoá được nhả.
- **Lần đầu bật IMK:** macOS yêu cầu xác nhận nguồn nhập bên thứ ba trong Cài đặt hệ thống → Bàn phím → Nguồn nhập.
- **Chống gõ lặp & bật/tắt nhanh:** EventTap tự động bỏ qua (`_isIMKInputSourceActive`) khi IMK đang chạy; bổ sung mục **"Chế độ IMK (vượt Secure Input)"** ngay trên menu bar.

##### Version 2.2.6: (14/12/2026) — Sửa dứt điểm lỗi mất gõ tiếng Việt sau ~1 giờ hoạt động
- **Triệt tiêu nghẽn Main Thread trong EventTap callback:** Loại bỏ lệnh ghi LaunchAgent & XPC `SMAppService` khỏi `fillData` (chỉ chạy lúc khởi động/đổi tuỳ chọn ở luồng nền), và cache nguồn nhập ngôn ngữ qua `kTISNotifySelectedKeyboardInputSourceChanged` thay vì gọi IPC `TISCopyCurrentKeyboardInputSource()` 2 lần cho mỗi phím bấm.
- **Self-Healing EventTap & chống App Nap:** Nâng cấp Watchdog tự động kiểm tra `CFMachPortIsValid`, tự tái tạo hoàn toàn `CGEventTap` (`recreateEventTap`) khi Mach port chết hoặc timeout lặp lại; giữ hoạt động `NSActivityLatencyCritical` + `NSAppSleepDisabled` chống App Nap.
- **Tự động Rehook sau khoá/tắt màn hình:** Bổ sung lắng nghe `com.apple.screenIsLocked`, `com.apple.screenIsUnlocked`, `NSWorkspaceScreensDidSleepNotification`, `NSWorkspaceScreensDidWakeNotification`, `NSWorkspaceSessionDidBecomeActiveNotification` và thêm nút **"Khởi động lại bộ gõ (Rehook)"** ngay trên menu bar.
- **Phát hiện & cảnh báo Secure Input bị kẹt:** Watchdog phát hiện khi ứng dụng khác (như Zalo, Chrome, trình quản lý mật khẩu) giữ Secure Input quá 3 giây và hiển thị đích danh tên ứng dụng ngay trên menu bar.

##### Version 2.2.5: (12/12/2026) — Sửa lỗi mở app nhưng không gõ được tiếng Việt
- Kiểm tra và xử lý đầy đủ chuỗi tạo, gắn RunLoop và kích hoạt `CGEventTap`.
- Không còn trạng thái menu bar hiển thị V nhưng EventTap không hoạt động.
- Tự mở đúng trang Accessibility khi quyền TCC bị thiếu hoặc bị reset.
- Đồng bộ RunLoop main khi khởi tạo và giải phóng EventTap.
- Chống vòng lặp xin quyền, nhân đôi biểu tượng menu và tự thử lại EventTap sau khi bật lại quyền hoặc máy thức dậy.

##### Version 2.2.4: (27/11/2026) — Sửa dứt điểm Auto-Update & Tự cài đặt hoàn chỉnh
- Sửa lỗi bấm 'Có' khi cập nhật bị thoát ứng dụng im lặng do thiếu `MacVietKeyUpdate.app` hoặc chỉ mở DMG thủ công.
- Tích hợp bộ tự động cập nhật kèm thanh tiến trình tải %, giải nén `ditto`, kiểm tra chữ ký `codesign`, thay thế an toàn (backup/rollback), xoá cờ kiểm dịch `xattr -cr` và tự khởi động lại phiên bản mới.
- Nhúng Designated Requirement cố định vào quy trình CI/CD GitHub Actions để bảo toàn quyền Trợ năng sau mỗi lần cập nhật.
- Đồng bộ `version.json` (`versionCode: 54`, `downloadZipUrl`), `Info.plist` và các gói cài đặt Universal + Apple Silicon.

##### Version 2.2.2: (23/11/2026) — Sửa dứt điểm lỗi tự bật Bảng điều khiển khi mở máy
- Sửa triệt để lỗi Bảng điều khiển tự bật lên khi khởi động macOS dù không chọn tùy chọn này.
- Khởi động hoàn toàn ẩn dưới thanh menu thông qua LaunchAgent chạy trực tiếp tệp nhị phân nền.
- Cơ chế thử lại khởi tạo hook bàn phím trong yên lặng (startEventTapQuietly).
- Phát hành bộ cài đặt đĩa ảo MacVietKey-v2.2.2-macOS.dmg và bản nén ZIP Universal Binary.

##### Version 2.2.1: (21/11/2026) — Phát hành bản nâng cấp hoàn thiện 360org & VuaOffice
- Chuẩn hóa 100% thông tin trong tab Thông tin của Bảng điều khiển sang 360 CORP & VUA HỆ THỐNG.
- Cập nhật trang chủ https://360org.github.io/MacVietKey/, website https://vuaoffice.com và email support@360.org.vn.
- Phím tắt chuyển ngôn ngữ mặc định Control + Space.
- Đóng gói đĩa ảo MacVietKey-v2.2.1-macOS.dmg và tệp nén Universal ZIP.

##### Version 2.2.0: (20/11/2026) — Bản phát hành chính thức MacVietKey (VuaOffice Suite)
- **Watchdog tự phục hồi EventTap:** Tích hợp bộ giám sát ngầm chu kỳ 1.0 giây từ EVKey, tự kích hoạt lại hook bàn phím khi macOS ngắt luồng.
- **Tối ưu Zero-IPC:** Loại bỏ quét cửa sổ `CGWindowListCopyWindowInfo` trên từng phím gõ, triệt tiêu độ trễ phím trên Spotlight, Chrome và Safari.
- **Sửa dứt điểm lỗi mất quyền Trợ năng khi tắt mở máy:** Nhúng Designated Requirement cố định `com.vuahethong.vuaoffice.macvietkey` vào chữ ký số và thêm vòng lặp chờ khởi động.
- **Cập nhật biểu tượng chính thức:** Tích hợp bộ `Icon.icns` 10 tầng chuẩn Apple (xanh công nghệ kèm phím ⌘), sửa dứt điểm icon chữ V đỏ cũ trong hộp thoại.
- **Cập nhật thông tin bản quyền VuaOffice:** Đồng bộ tên MacVietKey, liên kết GitHub 360org, website vuaoffice.com và bản quyền 360 CORP © 2026 trong hộp thoại Giới thiệu.
- **Hợp nhất Simple Telex:** Chuẩn hoá thành 1 lựa chọn Simple Telex duy nhất chuẩn Unikey / EVKey (gõ `w` ra `ư`, giữ nguyên dấu ngoặc vuông).
- **Sửa lỗi mở Bảng điều khiển:** Ánh xạ lại storyboard identifier và đưa cửa sổ nổi lên lớp trên cùng khi nhấn từ menu bar.
- **Phím tắt mặc định:** Thiết lập phím tắt chuyển ngôn ngữ mặc định thành `Control + Space`.
- **Kiến trúc Universal Binary:** Tương thích bản địa (Native) cả Apple Silicon (`arm64`) và Mac Intel (`x86_64`).
- **Bộ cài đặt đĩa ảo DMG:** Phát hành tệp cài đặt `.dmg` chuẩn Apple bên cạnh bản nén `.zip`.
- **Phát hành đa nền tảng:** Xuất bản đồng thời bộ cài đặt cho macOS, Windows (x64/x86) và Linux (Ubuntu).
- **Hỗ trợ Homebrew Cask:** Cung cấp công thức `Casks/macvietkey.rb` cho người dùng cài đặt nhanh qua dòng lệnh.

