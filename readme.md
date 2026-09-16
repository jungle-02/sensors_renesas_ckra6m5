# sensors_renesas_ckra6m5

Dự án firmware cho **Renesas RA6M5-CK** đọc dữ liệu từ 2 cảm biến:
- **ICP-10101**: áp suất, nhiệt độ, độ cao
- **ZMOD4410**: chất lượng không khí trong nhà (IAQ, TVOC, eCO2, ETOH)

## Mục lục
- [Tổng quan](#tổng-quan)
- [Tính năng chính](#tính-năng-chính)
- [Cấu trúc repository](#cấu-trúc-repository)
- [Luồng hoạt động](#luồng-hoạt-động)
- [Build và chạy](#build-và-chạy)
- [Hiệu chuẩn](#hiệu-chuẩn)
- [Lưu ý về file sinh tự động](#lưu-ý-về-file-sinh-tự-động)
- [License](#license)

## Tổng quan
Project name trong e² studio: **sensor_processing**.  
Firmware khởi tạo I2C mức thấp trên RA6M5, đọc ICP10101 theo chu kỳ nhanh, sau đó dùng nhiệt độ từ ICP10101 làm đầu vào bù cho thuật toán IAQ của ZMOD4410.

## Tính năng chính
- Khởi tạo và phục hồi bus I2C (bus recovery khi treo SDA/SCL)
- Đọc raw/OTP từ ICP10101 và chuyển đổi ra giá trị thực
- Tính độ cao tương đối từ chênh áp suất + offset thực địa
- Chạy state machine không-blocking cho ZMOD4410
- Xuất kết quả qua 2 struct:
  - `icp10101_results_t`: `pressure`, `temperature`, `altitude`
  - `zmod_results_t`: `iaq`, `tvoc`, `eco2`, `etoh`, `new_data_available`

## Cấu trúc repository

### Thư mục chính
- `src/`: mã ứng dụng và driver cảm biến
  - `hal_entry.c`: vòng lặp chính, điều phối 2 cảm biến
  - `sensor_libs/icp10101_driver.*`: xử lý ICP10101
  - `sensor_libs/zmod4410_driver.*`: xử lý ZMOD4410 + IAQ
  - `sensor_libs/ra6m5_i2c.*`: I2C low-level cho RA6M5
  - `sensor_libs/zmod4xxx.*`, `zmod4xxx_types.h`: hàm nền ZMOD4xxx
  - `sensor_libs/iaq_2nd_gen.h`, `lib_iaq_2nd_gen.a`: thư viện IAQ Gen2
- `ra_gen/`: mã sinh tự động từ FSP Configurator (`main.c`, `hal_data.*`, `vector_data.*`, ...)
- `ra_cfg/`: cấu hình FSP/BSP (`fsp_cfg/...`)
- `ra/`: mã BSP/FSP/CMSIS và board support RA6M5-CK
- `script/`: linker script (`fsp.lld`)
- `Debug/`: file build sinh tự động (`makefile`, `.o`, `.d`, `.elf`, `.map`, `.srec`, ...)
- `.settings/`, `.project`, `.cproject`: metadata dự án e² studio

### File gốc đáng chú ý
- `GUIDE.txt`: ghi chú vận hành/hiệu chuẩn cảm biến
- `configuration.xml`: cấu hình project
- `sensor_processing Debug_Flat.launch`, `sensor_processing Debug_Flat.jlink`: cấu hình debug/J-Link

## Luồng hoạt động
1. `hal_entry()` cấu hình SysTick 1ms, bus recovery, khởi tạo I2C.
2. Khởi tạo ICP10101 (đọc OTP) và ZMOD4410 (prepare sensor + init thuật toán).
3. Trong vòng lặp:
   - Đo ICP10101, tính áp suất/nhiệt độ/độ cao.
   - Gọi `zmod4410_loop_task()` để chạy state machine ZMOD.
   - Đọc kết quả qua `zmod4410_get_current_results()`.
4. Delay 10ms cho chu kỳ loop.

## Build và chạy
### Cách khuyến nghị (e² studio)
1. Mở e² studio và import project từ thư mục repo.
2. Chọn target board **RA6M5-CK**.
3. Build cấu hình `Debug`.
4. Flash và debug bằng J-Link với file launch có sẵn.

### Build bằng make (thư mục Debug)
Repository có sẵn `Debug/makefile` sinh tự động. Có thể build từ thư mục `Debug` bằng toolchain ARM/E2:
```bash
make -C Debug
```
> Lưu ý: đường dẫn toolchain/linker trong file sinh tự động có thể phụ thuộc môi trường máy build.

## Hiệu chuẩn
Theo `GUIDE.txt`, cần tinh chỉnh:
- Bù nhiệt ICP10101 tại `src/sensor_libs/icp10101_driver.c` (`*temperature = *temperature - 5.8f`)
- `offset_altitude` trong cùng file (mặc định `15.24f`) theo cao độ vị trí lắp đặt

Ngoài ra, giá trị ZMOD4410 thường cần thời gian ổn định (~3 phút, 60 samples) trước khi trả dữ liệu có ý nghĩa.

## Lưu ý về file sinh tự động
- Không chỉnh trực tiếp file trong `ra_gen/`, `ra/`, `Debug/` nếu không nắm rõ quy trình generate.
- `Debug/` chứa artifact build, có thể regenerate khi build lại.

## License
- Phần mã BSP/FSP/CMSIS thuộc Renesas (xem header từng file).
- Cấu hình/thư viện ZMOD4410 IAQ có header license riêng từ Renesas.
- Mã ứng dụng trong `src/` tuân theo chính sách của repository này.
