# Raspberry-Pi-Pico-Blink (RP2040 Firmware)

> **Đơn vị phát triển:** CÔNG TY TNHH CÔNG NGHỆ CHIPXA  
> **Mã số thuế (MST):** 0111399950  
> **Địa chỉ:** Đồng Lư - Hưng Đạo - Hà Nội - Việt Nam  
> **Tác giả:** Hoàng Tiến Sơn  
> **Hotline / Zalo:** 0971399950  

Dự án firmware chuẩn công nghiệp cho vi điều khiển **RP2040** (Raspberry Pi Pico và các biến thể RP2040 Type-C). Dự án sử dụng **Raspberry Pi Pico SDK**, biên dịch ra định dạng `.uf2` và hỗ trợ nạp firmware tự động qua **USB BOOTSEL** mà không cần mạch nạp ngoài (ST-Link, J-Link, SWD).

---

## 1. Thông Số Phần Cứng & Firmware

| Thông số | Chi tiết |
| :--- | :--- |
| **Microcontroller** | Raspberry Pi RP2040 (Dual-core ARM Cortex-M0+ @ 133MHz) |
| **Flash Interface** | USB Type-C / Micro-USB qua RP2040 ROM Bootloader (UF2) |
| **Builtin LED Pin** | GPIO 25 (`PICO_DEFAULT_LED_PIN`) |
| **Tần số nhấp nháy** | 500 ms BẬT / 500 ms TẮT (Tần số 1 Hz, chu kỳ 1000 ms) |
| **Debug Serial** | USB CDC Serial (115200 baud) & UART0 (GP0 TX / GP1 RX) |
| **Build System** | CMake + Ninja + ARM GCC Toolchain (`arm-none-eabi-gcc`) |

---

## 2. Cấu Trúc Thư Mục Dự Án

```
raspberry-pi-pico/
├── CMakeLists.txt              # Cấu hình biên dịch CMake cho RP2040
├── pico_sdk_import.cmake       # Bộ nạp SDK tự động tìm kiếm local/global SDK
├── src/
│   └── main.c                  # Firmware C điều khiển LED và gửi telemetry Serial
├── scripts/
│   ├── build.ps1               # Script tự động build firmware bằng CMake/Ninja
│   └── flash.ps1               # Script tự động quét ổ RPI-RP2 và nạp .uf2
├── pico-sdk/                   # Raspberry Pi Pico C/C++ SDK
├── build/                      # Thư mục chứa binaries sau khi build
│   ├── Raspberry-Pi-Pico-Blink.uf2   # File firmware để nạp trực tiếp qua BOOTSEL
│   ├── Raspberry-Pi-Pico-Blink.elf   # File ELF để gỡ lỗi (gdb)
│   ├── Raspberry-Pi-Pico-Blink.hex   # File HEX
│   └── Raspberry-Pi-Pico-Blink.bin   # File nhị phân thuần
└── README.md                   # Tài liệu hướng dẫn
```

---

## 3. Hướng Dẫn Biên Dịch (Build Firmware)

### Cách 1: Sử dụng script tự động (Khuyên dùng)
Mở PowerShell tại thư mục dự án và chạy:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build.ps1
```

### Cách 2: Biên dịch thủ công bằng lệnh CMake
```powershell
# 1. Tạo và chuyển vào thư mục build
mkdir build
cd build

# 2. Cấu hình CMake với Ninja
cmake -G "Ninja" -DCMAKE_BUILD_TYPE=Release ..

# 3. Biên dịch
cmake --build .
```

Sau khi hoàn tất, file `build/Raspberry-Pi-Pico-Blink.uf2` sẽ được tạo ra.

---

## 4. Hướng Dẫn Nạp Firmware (Flash qua USB BOOTSEL)

Quy trình nạp firmware thông qua giao thức USB Mass Storage tiêu chuẩn của RP2040:

```
PC (Windows) ──[USB Type-C]──> Raspberry Pi Pico ──[BOOTSEL Mode]──> Ổ đĩa RPI-RP2 ──[Copy .uf2]──> Tự động Reset & Chạy
```

### Các bước nạp:

1. **Đưa Pico vào chế độ BOOTSEL:**
   - Rút cáp USB Type-C khỏi Pico (hoặc khỏi PC).
   - Nhấn và **GIỮ** nút trắng có chữ **BOOTSEL** trên board.
   - Cắm cáp USB Type-C vào PC (trong lúc vẫn giữ nút).
   - Đợi 2 giây rồi **THẢ** nút BOOTSEL ra.
   - Trên máy tính sẽ xuất hiện một ổ đĩa USB mới mang tên **`RPI-RP2`** (có thể là ổ `D:`, `E:`, `F:`,...).

2. **Nạp firmware:**
   - **Tự động bằng script:**
     ```powershell
     powershell -ExecutionPolicy Bypass -File .\scripts\flash.ps1
     ```
     Script sẽ tự động quét chính xác ổ đĩa có nhãn `RPI-RP2`, copy file `Raspberry-Pi-Pico-Blink.uf2` vào, và báo cáo kết quả.

   - **Hoặc thủ công:**
     Kéo thả file `build/Raspberry-Pi-Pico-Blink.uf2` trực tiếp vào ổ đĩa `RPI-RP2`.

3. **Sau khi nạp:**
   - Ổ `RPI-RP2` sẽ tự động ngắt kết nối (unmount) và Pico tự reset.
   - Đèn LED trên Pico (GPIO 25) sẽ bắt đầu nhấp nháy chu kỳ **500 ms**.

---

## 5. Xem Log Debug Serial (USB CDC)

Firmware tích hợp cổng Serial qua chính cáp USB Type-C mà không cần module USB-to-TTL ngoài:

- **Baudrate:** 115200
- **Data bits:** 8
- **Stop bits:** 1
- **Parity:** None

Bạn có thể mở bất kỳ phần mềm Serial Monitor nào (như PuTTY, TeraTerm, VS Code Serial Monitor, Arduino Serial Monitor) chọn đúng cổng COM của Pico để xem log:
```
=======================================================
   Raspberry Pi Pico (RP2040) - LED Blink Firmware
=======================================================
 [INFO] System Clock    : 125 MHz
 [INFO] Builtin LED Pin : GPIO 25
 [INFO] Blink Interval  : 500 ms
 [INFO] Flash Interface : USB Type-C BOOTSEL (UF2)
 [INFO] Status          : Running firmware loop...
-------------------------------------------------------

[HEARTBEAT] Uptime: 1 s | LED: OFF | Toggles: 2
[HEARTBEAT] Uptime: 2 s | LED: OFF | Toggles: 4
...
```

---

## 6. Xử Lý Sự Cố Thường Gặp (Troubleshooting)

| Vấn đề | Nguyên nhân | Cách khắc phục |
| :--- | :--- | :--- |
| `PICO NOT DETECTED` | Pico chưa vào chế độ BOOTSEL hoặc cáp USB chỉ là cáp sạc nguồn | Sử dụng cáp USB có đường truyền dữ liệu (Data Cable). Rút cáp, giữ nút BOOTSEL và cắm lại. |
| Không xuất hiện ổ `RPI-RP2` | Cổng USB lỏng hoặc nút BOOTSEL chưa được nhấn giữ khi cắm nguồn | Kiểm tra lại Device Manager mục *Disk drives*. Đảm bảo giữ BOOTSEL trước khi cắm cáp. |
| Board Type-C clone không sáng LED | Một số board clone (như RP2040-Zero) dùng WS2812 RGB LED thay vì LED đơn ở GP25 | Nếu dùng RP2040-Zero hoặc board khác có LED ở chân khác, đổi giá trị `#define LED_PIN` trong `src/main.c` sang chân tương ứng. |

---

## 7. Thông Tin Tác Giả & Bản Quyền

- **Đơn vị phát triển:** CÔNG TY TNHH CÔNG NGHỆ CHIPXA
- **Mã số thuế (MST):** 0111399950
- **Địa chỉ:** Đồng Lư - Hưng Đạo - Hà Nội - Việt Nam
- **Tác giả:** Hoàng Tiến Sơn
- **Điện thoại / Hotline:** 0971399950
- **Hỗ trợ kỹ thuật:** Tư vấn thiết kế mạch phần cứng, phát triển Firmware Embedded IoT, vi điều khiển RP2040 / ARM Cortex-M / STM32 / ESP32.

