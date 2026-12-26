# MacVietKey — Changelog

## v2.3.4 (2026-12-26) — Kiểm Chứng Apple Silicon & Intel
----------------------------------------------------------
- [TEST] GitHub Actions macOS Apple Silicon chạy bản `arm64` của `tests/test_engine_output.cpp` và diff với baseline `x86_64` cho 24 chuỗi Telex/VNI/Simple Telex. Kết quả PASS: mọi codepoint Unicode đầu ra trùng khớp.
- [FIX] Kết luận có kiểm chứng: engine MacVietKey không tự đổi `thêm` thành `thềm` trên Apple Silicon; `thềm` chỉ xuất hiện khi chuỗi đầu vào có phím `f` (`theefm`).
- [NEW] `scripts/trace_keys.sh` ghi phím thô (keycode, app phát, nguồn HID/phần mềm, autorepeat) để truy nguồn phím phát sinh ngoài ý muốn trên máy gặp lỗi.
- [VERSION] Phát hành v2.3.4 (build 61).

## v2.3.3 (2026-12-20) — Phát Hành Lại
----------------------------------------
- [VERSION] Phát hành lại nội dung v2.3.2 với số phiên bản v2.3.3 (build 60) theo yêu cầu; không thay đổi chức năng hay mã nguồn ứng dụng.

## v2.3.2 (2026-12-20) — Hướng Dẫn Gỡ Khoá Bàn Phím & Thoát/Mở Lại Ứng Dụng Gây Kẹt
-------------------------------------------------------------------------------
- [NEW] Dòng cảnh báo ⚠ trên menu bấm được: hiện cách gỡ Secure Input (Cmd + Q ứng dụng vừa nhập mật khẩu, khoá/mở màn hình bằng mật khẩu, khởi động lại) kèm 8 ứng dụng vừa dùng.
- [NEW] Nút "thoát & mở lại" ứng dụng gây kẹt: chỉ hiện khi cùng một PID giữ Secure Input ≥30 giây trong lúc ứng dụng khác đang đứng trước (`SecureInputFix.h`), có hộp thoại xác nhận, dùng `terminate` (như Cmd + Q), chờ tối đa 10 giây rồi mở lại; ghi `STUCK`/`FIX` vào `~/Library/Logs/MacVietKey/SecureInput.log`.
- [FIX] Kiểm chứng thực tế: khi một ứng dụng nền giữ Secure Input, `kCGSSessionSecureInputPID` báo ứng dụng đang đứng trước; dòng ⚠ đổi thành "macOS báo: …" để không quy sai thủ phạm.
- [TEST] `tests/test_secure_input_fix.c` (11 case) chạy trong `macos-build.yml`.
- [VERSION] Phát hành v2.3.2 (build 59).

## v2.3.1 (2026-12-14) — Nhật Ký Secure Input & Đính Chính Chế Độ IMK
----------------------------------------------------------------------
- [NEW] Nhật ký Secure Input: Watchdog ghi mỗi lần Secure Input chuyển bật/tắt (`ON`/`OFF`), ứng dụng macOS báo đang giữ khoá, ứng dụng đang đứng trước và 8 lần chuyển ứng dụng gần nhất vào `~/Library/Logs/MacVietKey/SecureInput.log` (còn lại sau khi khởi động lại máy).
- [FIX] Đính chính v2.3.0: khi Secure Input bật, macOS vô hiệu hoá mọi Input Method bên thứ ba và ép về bàn phím ASCII, nên chế độ IMK **không** vượt được Secure Input. Đổi tên mục menu thành "Chế độ IMK (bộ gõ hệ thống)"; tuỳ chọn `AutoIMKOnSecureInput` vẫn mặc định tắt.
- [SECURITY] Gỡ log từng phím bấm (`[MacVietKeyIM] key=...`) và log client của `MacVietKeyIM` khỏi bản phát hành.
- [VERSION] Phát hành v2.3.1 (build 58), Universal 2 Binary (`arm64` + `x86_64`), macOS 11+.

## v2.3.0 (2026-12-14) — Chế Độ InputMethodKit (IMK) Vượt Secure Event Input
-----------------------------------------------------------------------------
- [NEW] Tích hợp front-end **InputMethodKit (`MacVietKeyIM.app`)**:
  * Đóng gói trong `Contents/Library/InputMethods/MacVietKeyIM.app`, tự động cài đặt vào `~/Library/Input Methods/` và đăng ký qua `TISRegisterInputSource`.
  * Sử dụng trực tiếp engine C++ của MacVietKey (Telex, VNI, Simple Telex, kiểm tra chính tả, gõ tắt) ở tầng Text Input Manager, **không bị `IsSecureEventInputEnabled` chặn**.
- [IMPROVE] Tự động chuyển đổi sang IMK khi `Secure Event Input` bị giữ kẹt (tuỳ chọn `AutoIMKOnSecureInput`, mặc định tắt cho tới khi xác nhận trên máy thật):
  * Khi Watchdog phát hiện ứng dụng khác (Zalo, Google Chrome, trình quản lý mật khẩu...) giữ `Secure Event Input` quá 3 giây, MacVietKey tự động chuyển sang `MacVietKeyIM` để người dùng vẫn gõ tiếng Việt bình thường và tự động chuyển về `CGEventTap` khi khoá được nhả.
  * Thêm mục **"Chế độ IMK (vượt Secure Input)"** trên menu bar để bật/tắt thủ công bất cứ lúc nào.
  * `MacVietKeyCallback` tự động pass-through khi `_isIMKInputSourceActive` bật, đảm bảo không bao giờ gõ trùng ký tự.
- [VERSION] Phát hành v2.3.0 (build 57), Universal 2 Binary (`arm64` + `x86_64`) tương thích macOS 11+.

## v2.2.6 (2026-12-14) — Khắc Phục Triệt Để Lỗi Mất Bộ Gõ Sau ~1 Giờ & Self-Healing EventTap
------------------------------------------------------------------------------------------
- [FIX] Loại bỏ toàn bộ I/O và XPC khỏi đường nóng xử lý phím (`MacVietKeyCallback` / `fillData`):
  * Tách `[self setRunOnStartup:]` khỏi `fillData` (chỉ đồng bộ bất đồng bộ trên background queue lúc khởi động hoặc khi người dùng thay đổi tuỳ chọn "Khởi động cùng macOS"), ngăn chặn tình trạng ghi file plist + XPC `SMAppService`/`SMLoginItemSetEnabled` làm treo Main Thread khi bấm `Ctrl + Space` hoặc chuyển ứng dụng.
  * Thay thế gọi `TISCopyCurrentKeyboardInputSource()` và `[currentLanguage isLike:@"en"]` trên từng phím KeyDown/KeyUp bằng biến cache cập nhật theo thông báo `kTISNotifySelectedKeyboardInputSourceChanged`, giảm độ trễ callback xuống mức micro-giây và sửa lỗi rò rỉ `TISInputSourceRef`.
  * Sửa lỗi mask `vLanguage = (_languageTemp & 0x01)` trong `OnActiveAppChanged()`.
- [IMPROVE] Watchdog tự phục hồi (Self-Healing EventTap) & chống App Nap:
  * Kiểm tra cả `CFMachPortIsValid(eventTap)`, `CGEventTapIsEnabled(eventTap)` và đếm chuỗi `kCGEventTapDisabledByTimeout` lặp lại để tự động huỷ và tái tạo hoàn toàn `CGEventTap` (`recreateEventTap`) thay vì chỉ gọi `CGEventTapEnable`.
  * Kích hoạt `NSProcessInfo` activity (`NSActivityUserInitiatedAllowingIdleSystemSleep | NSActivityLatencyCritical`) cùng khoá `NSAppSleepDisabled` trong `Info.plist` ngăn macOS đưa tiến trình nền `LSUIElement` vào App Nap.
  * Bổ sung lắng nghe đủ sự kiện khoá/mở khoá màn hình (`com.apple.screenIsLocked` / `com.apple.screenIsUnlocked`), tắt/bật màn hình (`NSWorkspaceScreensDidSleepNotification` / `NSWorkspaceScreensDidWakeNotification`) và chuyển phiên (`NSWorkspaceSessionDidBecomeActiveNotification`) để tự động rehook và reset trạng thái phím.
  * Thêm mục **"Khởi động lại bộ gõ (Rehook)"** ngay trên menu bar để khôi phục nhanh tức thì không cần thoát ứng dụng.
- [NEW] Cảnh báo trực quan khi macOS Secure Event Input đang chặn bộ gõ:
  * Watchdog kiểm tra `IsSecureEventInputEnabled()` và đọc `kCGSSessionSecureInputPID` (bỏ qua khi màn hình đang khoá); nếu một ứng dụng (như Zalo, Google Chrome, trình quản lý mật khẩu) giữ Secure Input quá 3 giây, menu bar MacVietKey tự hiển thị cảnh báo ghi rõ tên ứng dụng đang khoá bàn phím và tự phục hồi ngay khi ứng dụng đó nhả khoá.
- [VERSION] Phát hành v2.2.6 (build 56), giữ nguyên Universal Binary cho Apple Silicon (`arm64`) và Mac Intel (`x86_64`).

## v2.2.5 (2026-12-12) — Khắc Phục EventTap Không Hoạt Động & Tự Phục Hồi Quyền Trợ Năng
-----------------------------------------------------------------------------------
- [FIX] Sửa lỗi biểu tượng MacVietKey xuất hiện ở thanh menu nhưng không thể gõ tiếng Việt:
  * Xác thực đầy đủ ba giai đoạn khởi tạo `CGEventTap`: tạo tap, tạo RunLoop source và enable tap. Ứng dụng không còn báo trạng thái chạy khi EventTap bị TCC từ chối.
  * Gắn `CFMachPort` vào `CFRunLoopGetMain()` nhất quán khi khởi tạo và giải phóng, giúp EventTap nhận phím ổn định trên macOS mới.
  * Khi EventTap không thể tạo sau các lần thử lại, MacVietKey tự mở trực tiếp trang Privacy & Security → Accessibility thay vì để người dùng thấy biểu tượng V nhưng không có bộ gõ.
- [TCC] Cập nhật điều hướng Accessibility chuẩn macOS 13+ bằng URL scheme `Privacy_Accessibility`, đồng thời gọi `AXIsProcessTrustedWithOptions` trước để MacVietKey luôn xuất hiện trong danh sách Trợ năng.
- [FIX] Chống vòng lặp hộp thoại xin quyền và nhân đôi biểu tượng thanh menu khi quyền TCC báo đã bật nhưng bị cũ (stale): chỉ hiện một thông báo hướng dẫn, sau đó tự thử lại EventTap im lặng trong khoảng 60 giây.
- [FIX] Sau khi máy thức dậy (wake), EventTap được khởi tạo lại có cơ chế thử lại; dọn `CFMachPortInvalidate` đúng chuẩn khi khởi tạo thất bại.
- [CI/CD] `macos-build.yml` chỉ build kiểm thử và lưu artifact; tệp cài đặt trên GitHub Release lấy duy nhất từ thư mục `release/` đã kiểm chứng để checksum Homebrew Cask luôn khớp.
- [VERSION] Phát hành v2.2.5 (build 55), giữ nguyên Universal Binary cho Apple Silicon và Mac Intel.

## v2.2.4 (2026-11-27) — Tự Động Cập Nhật & Tự Cài Đặt Hoàn Chỉnh (True Auto-Update)
-----------------------------------------------------------------------------------
- [AUTO-UPDATE] Sửa dứt điểm lỗi bấm 'Có' khi có bản mới nhưng không tự cài đặt được:
  * Thay thế cơ chế helper cũ (`MacVietKeyUpdate.app` không tồn tại gây thoát app im lặng) bằng bộ tự động cập nhật tích hợp sẵn `MacVietKeyUpdater`.
  * Hiển thị cửa sổ tiến trình tải không chặn luồng (`NSPanel` + `NSProgressIndicator` % MB thực tế) hỗ trợ nút Huỷ an toàn.
  * Tự động tải gói Universal ZIP (`downloadZipUrl` trong `version.json`, dự phòng tự động fallback sang `.dmg` nếu cần), giải nén bằng `ditto -xk`, xoá cờ kiểm dịch `xattr -cr` và xác thực chữ ký `codesign --verify --deep --strict` trước khi cài đặt.
  * Tự động thay thế ứng dụng đang chạy qua tiến trình tách rời với cơ chế backup & rollback an toàn (hỗ trợ cấp quyền qua AppleScript nếu thư mục Applications bị khoá), rồi tự khởi động lại phiên bản mới kèm thông báo cập nhật thành công.
  * Khắc phục lỗi `checkNewVersion:` không gọi callback phục hồi nút kiểm tra khi mất mạng và thêm `NSURLRequestReloadIgnoringLocalCacheData` chống cache cũ `version.json`.
- [CI/CD] Cập nhật `.github/workflows/macos-build.yml` nhúng Designated Requirement cố định (`designated => identifier "com.vuahethong.vuaoffice.macvietkey"`) khi ký ad-hoc để quyền Accessibility không bao giờ bị mất sau khi tự động cập nhật.
- [VERSION] Đồng bộ `CFBundleVersion` (54), `versionCode` (54), `Info.plist` (bản quyền 360 CORP, category productivity) và bộ cài đặt Universal + Apple Silicon DMG/ZIP.

## v2.2.3 (2026-11-24) — Tự Động Build Apple Silicon Trên GitHub Actions, Khắc Phục Auto Update & Tối Ưu Mobile Docs
--------------------------------------------------------------------------------------------------------------------
- [CI/CD] Tự động hoá quy trình biên dịch macOS trên GitHub Actions runner Apple Silicon (`macos-15`):
  * Biên dịch Universal 2 Binary (`arm64` & `x86_64`) qua `xcodebuild` và kiểm chứng kiến trúc với `lipo -info`.
  * Đóng gói tự động cả 3 định dạng: `MacVietKey-v...-macOS.dmg` (Universal), `MacVietKey-v...-macOS-arm64.dmg` (Bản tối ưu Native cho Apple Silicon M1/M2/M3/M4) và `MacVietKey-v...-macOS.zip`.
  * Tuân thủ nghiêm ngặt nguyên tắc Publish Tag & Build: Commit nhánh master chỉ kiểm thử và lưu artifact; chỉ khi push release tag `v*` mới kích hoạt upload bộ cài đặt lên GitHub Release.
- [AUTO-UPDATE] Tái cấu trúc hoàn toàn cơ chế Tự động kiểm tra và Tải bản cập nhật (Auto Update & Download Update):
  * Thay thế helper cũ bằng tiến trình tải trực tiếp tệp `.dmg` bản mới nhất vào thư mục Downloads qua `NSURLSessionDownloadTask`.
  * Tự động mở đĩa ảo cài đặt `.dmg` ngay khi tải xong và thông báo hướng dẫn người dùng kéo thả vào Applications.
  * Dự phòng fallback mở trang phát hành GitHub Releases chính thức nếu gặp sự cố mạng, loại bỏ hoàn toàn lỗi văng/tắt app đột ngột.
- [RESPONSIVE] Sửa dứt điểm lỗi hiển thị trên thiết bị di động (Mobile Responsive) cho `https://360org.github.io/MacVietKey`:
  * `docs/changelog.html`: Bổ sung toàn diện media queries cho mobile (< 640px), sửa lỗi vỡ đôi chữ "Tải Về" trên thanh header, chuyển đổi danh sách thay đổi sang giao diện card từng mục thoáng mắt, không còn bị bóp nghẹt badge tag.
  * `docs/index.html`: Cân chỉnh lề, font chữ, bảng tính năng, câu hỏi thường gặp và tổ chức lại các nút tải về Hero CTA hỗ trợ đầy đủ nhận diện Apple Silicon và Intel.
- [VERSION] Cập nhật `version.json` bổ sung trường liên kết tải về `downloadUrl` và `releaseUrl`.

## v2.2.2 (2026-11-23) — Bản Phát Hành Sửa Dứt Điểm Lỗi Khởi Động & Chạy Ẩn Nền
-------------------------------------------------------------------------
- [FIX] Sửa triệt để hiện tượng Bảng điều khiển (Dashboard) tự bật lên màn hình khi mở máy:
  * Loại bỏ hoàn toàn lệnh gọi mở Bảng điều khiển khi khởi tạo hook bàn phím trong AppDelegate.m.
  * Bổ sung cơ chế thử lại khởi tạo phím trong yên lặng (startEventTapQuietly:5) tuân thủ 100% cấu hình ShowUIOnStartup.
  * Giới hạn applicationShouldHandleReopen chỉ kích hoạt khi người dùng bật biểu tượng Dock và chủ động nhấn vào.
  * Cập nhật LaunchAgent chạy trực tiếp tệp nhị phân nền mà không kích hoạt Finder hoặc sự kiện mở cửa sổ.
- [RELEASE] Phát hành bộ cài đặt đĩa ảo MacVietKey-v2.2.2-macOS.dmg và tệp nén ZIP Universal Binary.

## v2.2.1 (2026-11-21) — Phát Hành Bản Nâng Cấp Hoàn Thiện & Audit Toàn Diện
-------------------------------------------------------------------------
- [BRANDING] Rà soát và chuyển đổi 100% thông tin trong tab Thông tin của Bảng điều khiển sang 360 CORP & VUA HỆ THỐNG:
  * Trang chủ chính thức: https://360org.github.io/MacVietKey/
  * Website hệ sinh thái: https://vuaoffice.com
  * Hòm thư hỗ trợ kỹ thuật: support@360.org.vn
  * Bản quyền pháp lý: 360 CORP & VUA HỆ THỐNG © 2026
  * Sửa sạch triệt để toàn bộ chuỗi cũ trong tệp giao diện nhị phân NIB và mã nguồn ViewController.m.
- [UI] Bổ sung hàm đệ quy updateInfoLabelsInView: tự động chuẩn hóa nhãn khi bảng điều khiển mở lên.
- [SHORTCUT] Khóa cứng phím tắt chuyển ngôn ngữ mặc định thành Control + Space (0x31000131).
- [RELEASE] Đóng gói bộ cài đặt đĩa ảo MacVietKey-v2.2.1-macOS.dmg và bản nén ZIP Universal Binary.

## v2.2.0 (2026-11-20) — Bản Phát Hành Chính Thức Toàn Diện (Hệ Sinh Thái VuaOffice)
----------------------------------------------------------------------------------

### 1. Khắc phục triệt để lỗi gõ phím & Tích hợp Watchdog từ EVKey
- **[WATCHDOG] Tự động phục hồi EventTap:** Tích hợp bộ giám sát ngầm chạy chu kỳ 1.0 giây bằng GCD Dispatch Timer. Khi macOS tự động vô hiệu hoá hook bàn phím do timeout (`kCGEventTapDisabledByTimeout` hoặc `kCGEventTapDisabledByUserInput`), MacVietKey lập tức kích hoạt lại ngay tức thì mà không cần khởi động lại ứng dụng.
- **[PERF] Tối ưu hóa Zero-IPC Fast-Path:** Loại bỏ hoàn toàn lệnh gọi `CGWindowListCopyWindowInfo` trên mỗi phím bấm trong hàm kiểm tra Spotlight. Triệt tiêu 100% hiện tượng lag/đơ bàn phím khi soạn thảo trên Spotlight, Google Chrome và Safari.
- **[ENGINE] Vá lỗi rò rỉ bộ nhớ CoreFoundation:** Loại bỏ lệnh gọi `CFRelease(langRef)` dư thừa trên đối tượng lấy từ mảng trong hàm kiểm tra ngôn ngữ bàn phím, ngăn ngừa lỗi crash ngầm.

### 2. Sửa lỗi mất quyền Trợ năng (Accessibility) khi tắt máy mở lại
- **[TCC] Nhúng Designated Requirement cố định:** Ký chữ ký số ứng dụng với tham số `designated => identifier "com.vuahethong.vuaoffice.macvietkey"`. Cơ sở dữ liệu bảo mật TCC của macOS ghi nhận quyền vĩnh viễn theo Bundle ID thay vì mã băm nhị phân tạm thời, không bao giờ bị hỏi lại quyền sau khi khởi động lại máy.
- **[BOOT] Bổ sung vòng lặp chờ khởi động an toàn:** Thêm cơ chế kiểm tra 10 lần với độ trễ 500ms khi máy vừa bật lên để chờ dịch vụ bảo mật TCC nạp xong dữ liệu, xoá bỏ hoàn toàn các cảnh báo cấp quyền giả mạo lúc khởi động.
- **[UX] Tự động kích hoạt khi bật quyền:** Bổ sung luồng tự động nhận diện khi người dùng vừa gạt bật quyền trong Cài đặt hệ thống để tiếp tục chạy bàn phím ngay lập tức mà không bắt buộc tắt đi bật lại phần mềm.

### 3. Nhận diện thương hiệu chuẩn 360 CORP & VuaOffice
- **[ICON] Bộ biểu tượng Apple ICNS chính thức:** Trích xuất và tạo bộ `Icon.icns` đầy đủ 10 tầng chuẩn Retina từ bản thiết kế chính thức (nền vuông bo góc xanh công nghệ, chữ V và phím Command ⌘).
- **[ALERT] Gán biểu tượng trực tiếp cho hộp thoại:** Bổ sung lệnh nạp và gán `[alert setIcon:appIcon]` và `[NSApp setApplicationIconImage:appIcon]` trực tiếp trong mã nguồn, loại bỏ hoàn toàn biểu tượng chữ V màu đỏ cũ của OpenKey.
- **[BRANDING] Cập nhật toàn diện hộp thoại Giới thiệu (About):** Chuyển đổi tên ứng dụng thành `MacVietKey`, cập nhật liên kết trang chủ GitHub `https://github.com/360org/MacVietKey`, website `https://vuaoffice.com` và bản quyền `360 CORP & VUA HỆ THỐNG © 2026`.
- **[IDENTIFIER] Chuẩn hoá hệ thống phân cấp Bundle ID:**
  * Application Bundle ID: `com.vuahethong.vuaoffice.macvietkey`
  * Helper Bundle ID: `com.vuahethong.vuaoffice.macvietkey.helper`
  * Category: `public.app-category.productivity`

### 4. Tinh chỉnh giao diện & Phím tắt tiện dụng
- **[UI] Hợp nhất kiểu gõ Simple Telex:** Loại bỏ phân nhánh gây khó hiểu (Simple Telex 1 và 2), gộp thành một lựa chọn duy nhất **Simple Telex** chuẩn theo Unikey và EVKey (gõ `w` ra `ư`, giữ nguyên phím ngoặc vuông `[` `]` cho người dùng văn phòng và lập trình).
- **[FIX] Sửa lỗi mở Bảng điều khiển (Control Panel):** Bổ sung ánh xạ định danh storyboard trong `Main.storyboardc/Info.plist`, thêm cơ chế fallback và lệnh `[NSApp activateIgnoringOtherApps:YES]` giúp cửa sổ bảng điều khiển luôn nổi lên lớp trên cùng khi bấm từ thanh menu.
- **[SHORTCUT] Thiết lập phím tắt mặc định:** Cập nhật phím tắt chuyển ngôn ngữ mặc định thành **`Control + Space`** trong cả mã nguồn cốt lõi và cấu hình người dùng.

### 5. Đa nền tảng, Đóng gói DMG & Tự động hoá CI/CD
- **[ARCH] macOS Universal Binary:** Tệp thực thi nhị phân hợp nhất hỗ trợ bản địa (Native) 100% trên cả **Apple Silicon (M1/M2/M3/M4, arm64)** và **Mac Intel (x86_64)**.
- **[DMG] Bộ cài đặt đĩa ảo macOS (.dmg):** Đóng gói bộ cài đặt chuẩn Apple với đường dẫn tắt kéo thả vào thư mục `/Applications`.
- **[MULTI-PLATFORM] Hỗ trợ song song Windows và Linux:**
  * Windows 64-bit và 32-bit đóng gói tự động qua MSBuild.
  * Linux Ubuntu 22.04 / 24.04 biên dịch Engine xử lý tiếng Việt CLI và bộ thư viện C++ tương thích.
- **[HOMEBREW] Công thức Homebrew Cask:** Cung cấp tệp `Casks/macvietkey.rb` hỗ trợ cài đặt nhanh qua lệnh `brew install --cask`.
- **[DOCS] Trang tài liệu trực tuyến GitHub Pages:** Xây dựng website tài liệu chuyên nghiệp chuẩn phong cách VuaOffice tại `https://360org.github.io/MacVietKey/`.
