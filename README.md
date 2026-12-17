# StudentTrack – Quản lý kết quả học tập và công tác xã hội

StudentTrack là ứng dụng web giúp sinh viên theo dõi điểm từng môn, tính điểm cần đạt để hoàn thành mục tiêu, so sánh GPA qua nhiều năm học, lưu minh chứng công tác xã hội (CTXH) và quản lý công việc cá nhân.

**Chạy trên máy đã cấu hình** — Nhấp đúp [start.bat](start.bat) rồi mở [StudentTrack](http://localhost:5173/) nếu trình duyệt chưa tự mở. Dùng [stop.bat](stop.bat) khi kết thúc. Máy đã có dữ liệu cần bỏ qua bước khởi tạo SQL vì tệp này xóa các bảng cũ.

**Tra cứu nhanh** — [Cài đặt](#6-cài-đặt-và-vận-hành) · [Chạy thủ công](#chạy-thủ-công) · [Xử lý lỗi](#khi-gặp-lỗi-khởi-động) · [Hình và bảng cho báo cáo Word](#phụ-lục-c-chuẩn-bị-báo-cáo-word)

## Mục lục

1. [Tổng quan đề tài](#1-tổng-quan-đề-tài)
2. [Chức năng và quy trình sử dụng](#2-chức-năng-và-quy-trình-sử-dụng)
3. [Kiến trúc hệ thống](#3-kiến-trúc-hệ-thống)
4. [Thiết kế cơ sở dữ liệu](#4-thiết-kế-cơ-sở-dữ-liệu)
5. [Quy tắc tính điểm và GPA](#5-quy-tắc-tính-điểm-và-gpa)
6. [Cài đặt và vận hành](#6-cài-đặt-và-vận-hành)
7. [Kiểm thử và kết quả](#7-kiểm-thử-và-kết-quả)
8. [Đánh giá và hướng phát triển](#8-đánh-giá-và-hướng-phát-triển)

Phụ lục gồm [danh sách API](#phụ-lục-a-danh-sách-api), [cấu trúc mã nguồn](#phụ-lục-b-cấu-trúc-mã-nguồn) và [gợi ý chuẩn bị báo cáo](#phụ-lục-c-chuẩn-bị-báo-cáo-word).

## 1. Tổng quan đề tài

### Bài toán

Một sinh viên đạt 8 điểm giữa kỳ với trọng số 30% đã tích lũy 2,40 điểm trên thang 10. Nếu đặt mục tiêu 7,50 cho cả môn, sinh viên cần đạt trung bình `(7,50 − 2,40) / 0,70 ≈ 7,29` cho 70% còn lại. Việc theo dõi phức tạp hơn khi một môn có nhiều bài kiểm tra, bài tập nhóm và đồ án chấm theo tiêu chí.

Ngoài kết quả học tập, sinh viên cần lưu ảnh tham gia hoạt động CTXH để đối chiếu số ngày được ghi nhận và theo dõi hạn hoàn thành công việc. Đồ án tập hợp các thông tin này trong một tài khoản cá nhân.

### Mục tiêu và phạm vi

- Tổ chức kết quả theo năm học, học kỳ, môn và thành phần điểm. Phân biệt phần điểm đã tích lũy với trung bình của phần đã chấm.
- Tính điểm cần đạt, xác định môn cần chú ý và tổng hợp điểm trung bình theo tín chỉ (GPA) ở cấp học kỳ, năm và toàn khóa.
- Đối chiếu điểm tự tính và ngày CTXH có minh chứng với số liệu nhà trường mà sinh viên nhập.
- Theo dõi công việc, hạn hoàn thành và mức ưu tiên độc lập với năm học.

**Đối tượng sử dụng** là sinh viên. Khách có thể đăng ký hoặc đăng nhập. Sau khi đăng nhập, sinh viên quản lý dữ liệu của mình. Phiên bản này chưa có cổng cho giảng viên hay phòng công tác sinh viên và chưa đồng bộ dữ liệu với nhà trường. Các trạng thái học tập chỉ mang tính tham khảo cho sinh viên.

## 2. Chức năng và quy trình sử dụng

### Các trường hợp sử dụng

| Mã | Màn hình | Thao tác chính và kết quả |
| --- | --- | --- |
| UC01 | Tài khoản (`/register`, `/login`) | Đăng ký, đăng nhập bằng email, kiểm tra phiên và đăng xuất. |
| UC02 | Tổng quan (`/`) | Chọn năm và học kỳ để xem số môn, GPA, số môn hoàn thành, môn cần chú ý, biểu đồ cột về điểm và biểu đồ tròn về trạng thái. |
| UC03 | Quản lý học tập (`/study`) | Thêm, sửa, xóa năm học, học kỳ và môn. Đặt tín chỉ, mục tiêu và điểm nhà trường cho từng môn. |
| UC04 | Quản lý điểm trong `/study` | Phân bổ trọng số, nhập điểm theo ba phương thức, xem tiến độ và điểm cần đạt. |
| UC05 | Kết quả theo năm học trong `/study` | So sánh GPA, tín chỉ và số môn đạt mục tiêu giữa các năm. Chọn năm để xem từng học kỳ. |
| UC06 | Công tác xã hội (`/social`) | Tạo, sửa, xóa hoạt động, tải và xem ảnh minh chứng, đối chiếu số ngày theo năm. |
| UC07 | To-do List (`/todo`) | Quản lý công việc, đặt hạn, chọn ưu tiên, đánh dấu hoàn thành và lọc theo trạng thái. |

### Từ đăng ký đến theo dõi điểm

1. Chọn **Đăng ký ngay**. Nhập mã sinh viên (tối đa 30 ký tự), họ tên, email và mật khẩu ít nhất 8 ký tự. Mã sinh viên và email phải chưa được đăng ký. Đăng nhập bằng email và mật khẩu vừa tạo.
2. Trong **Quản lý học tập**, chọn **Thêm năm học** → **Thêm học kỳ** → **Thêm môn học**. Mỗi năm có tối đa 3 học kỳ. Mỗi môn có 1–10 tín chỉ và điểm mục tiêu từ 0 đến 10, mặc định là 5.
3. Trên thẻ môn, chọn **Quản lý điểm** → **Thêm thành phần**. Chọn cách tính điểm, nhập trọng số, lưu rồi nhập điểm. Sau khi tạo, bạn có thể sửa tên và trọng số. Cách tính điểm được cố định khi tạo.
4. Mở **Tổng quan** để xem GPA học kỳ, biểu đồ tiến độ và các môn cần chú ý. Khi môn đã tổng kết và có **Điểm nhà trường**, cột **Chênh lệch** hiển thị hiệu giữa điểm tổng kết do ứng dụng tính và điểm nhà trường.

### So sánh các năm học

Trong **Quản lý học tập → Kết quả theo năm học**, chọn một dòng để xem các học kỳ và môn học của năm đó. Khi thu gọn bảng, bạn vẫn có thể đổi năm bằng danh sách **Năm học**. Trang ghi nhớ học kỳ vừa chọn của từng năm cho đến khi bạn rời trang.

Các năm được xếp giảm dần theo tên, có xét giá trị số. Nên đặt tên nhất quán như `2025–2026` và `2026–2027`. Nếu năm đang chọn và năm ngay bên dưới đều có GPA, ứng dụng hiển thị mức chênh lệch giữa hai năm.

### Công tác xã hội

- Khi thêm hoặc sửa **năm học** trong **Quản lý học tập**, nhập mục tiêu CTXH và số ngày nhà trường xác nhận.
- Trong **Công tác xã hội**, chọn năm rồi chọn **Thêm hoạt động**. Nhập tên, ngày tham gia và số ngày từ 0,01 đến 365. Chỉ có thể đính kèm ảnh lúc tạo hoạt động, tối đa 5 ảnh JPG/JPEG/PNG, mỗi ảnh tối đa 5 MB. Chọn **Xem ảnh** trong lịch sử để xem lại.
- **Ngày có minh chứng** chỉ cộng số ngày của hoạt động có ít nhất một ảnh. Hoạt động có nhiều ảnh vẫn chỉ được tính một lần. **Chênh lệch đối chiếu** bằng số ngày có minh chứng trừ số ngày nhà trường xác nhận.

### To-do List

Chọn **Thêm công việc** để nhập tiêu đề, ghi chú, hạn và mức ưu tiên (thấp, trung bình hoặc cao). Công việc chưa hoàn thành có ngày đến hạn trước hôm nay được gắn nhãn **Quá hạn**. Có thể đánh dấu hoàn thành, mở lại việc đã xong và lọc theo **Tất cả**, **Đang làm**, **Hoàn thành**. Công việc gắn với tài khoản nên có thể tạo ngay cả khi chưa có năm học.

### Yêu cầu phi chức năng

| Yêu cầu | Cách triển khai |
| --- | --- |
| Dễ sử dụng trên nhiều kích thước màn hình | CSS điều chỉnh bố cục theo chiều rộng. Người dùng có thể thu gọn bảng so sánh năm và xem trạng thái bằng cả chữ lẫn màu. |
| Phân tách dữ liệu cá nhân | Mỗi yêu cầu truy cập dữ liệu cá nhân cần có phiên hợp lệ. Máy chủ kiểm tra quyền sở hữu khi truy vấn. |
| Nhất quán kết quả | Chi tiết môn, thống kê học kỳ và bảng so sánh năm dùng chung các hàm tính điểm. Điểm chưa chấm được phân biệt với điểm 0. |
| Khả năng bảo trì | Tách mã giao diện, API và dịch vụ tính điểm. Các quy tắc học tập có kiểm thử tự động để đối chiếu sau khi sửa mã. |

## 3. Kiến trúc hệ thống

![Kiến trúc StudentTrack từ trình duyệt đến API, MySQL và thư mục ảnh](docs/kien-truc.svg)

*Hình 1. Luồng trao đổi dữ liệu giữa giao diện, máy chủ và nơi lưu trữ.*

### Công nghệ và trách nhiệm

| Thành phần | Công nghệ | Vai trò trong StudentTrack |
| --- | --- | --- |
| Giao diện | React 18, React Router 7, Vite 6 | Hiển thị các trang, quản lý trạng thái biểu mẫu, điều hướng và tạo bản build. |
| Trực quan hóa | Chart.js 4, react-chartjs-2, Lucide React, CSS | Vẽ biểu đồ tiến độ, phân loại môn, hiển thị biểu tượng và điều chỉnh bố cục theo chiều rộng màn hình. |
| Kết nối | Axios, HTTP, JSON | Gửi yêu cầu kèm JWT, chuyển dữ liệu về giao diện và tải ảnh dưới dạng Blob. |
| Máy chủ | Node.js, Express 4 | Định tuyến dưới `/api`, kiểm tra dữ liệu, xử lý nghiệp vụ, gọi truy vấn và trả kết quả. |
| Xác thực và cấu hình HTTP | bcryptjs, jsonwebtoken, Helmet, CORS | Băm mật khẩu, ký và xác thực JWT, cấu hình tiêu đề HTTP và địa chỉ giao diện được phép gọi API từ trình duyệt. |
| Dữ liệu | MySQL, InnoDB, mysql2/promise | Lưu bản ghi, duy trì khóa ngoại, dùng nhóm kết nối và giao dịch khi cần ghi nhiều thay đổi. |
| Ảnh minh chứng | Multer, file-type, hệ thống tệp | Kiểm tra giới hạn và loại ảnh, tạo tên tệp bằng UUID, lưu ảnh gốc trên máy chủ. |

Xem các thư viện trong [frontend/package.json](frontend/package.json) và [backend/package.json](backend/package.json).

### Luồng xử lý khi lưu một điểm trực tiếp

1. Sinh viên mở **Quản lý điểm** của một môn, nhập điểm và chọn **Lưu điểm**. `ComponentEditor` gửi `PUT /api/components/:id/score` với dữ liệu như `{"score":8}`.
2. Axios gắn JWT. Middleware xác thực chữ ký, thời hạn và gán mã tài khoản vào `req.user.id`.
3. Hàm `directScore` kiểm tra chủ sở hữu qua quan hệ thành phần → môn → học kỳ → năm học. Backend kiểm tra phương thức `direct` và khoảng điểm 0–10 trước khi cập nhật `grade_components.score`.
4. Sau khi lưu thành công, giao diện tải lại chi tiết môn và tổng hợp các năm. Dịch vụ tính điểm cập nhật trọng số đã chấm, điểm cần đạt và GPA nếu môn đã đủ điều kiện.

### Kiểm soát truy cập và tính toàn vẹn

- Khi đăng ký, backend băm mật khẩu bằng bcrypt với hệ số chi phí 12. Khi đăng nhập thành công, trình duyệt lưu JWT và hồ sơ trong `localStorage`. Ứng dụng kiểm tra lại phiên qua `/api/auth/me` khi đổi trang. Khi đăng xuất hoặc nhận HTTP 401, giao diện xóa thông tin đăng nhập đã lưu.
- API lấy mã tài khoản từ JWT. Các truy vấn dùng tham số và kiểm tra quyền trực tiếp theo `user_id` hoặc qua bảng cha. API đọc ảnh kiểm tra chủ sở hữu hoạt động trước khi gửi tệp.
- Khi thêm hoặc sửa thành phần, backend dùng giao dịch và `SELECT ... FOR UPDATE` để khóa môn trước khi kiểm tra tổng trọng số. Khi sửa, trọng số cũ được loại khỏi tổng trước khi xét giá trị mới.
- Khi tạo hoạt động, backend kiểm tra phần mở rộng, MIME và chữ ký tệp. Bản ghi hoạt động và các bản ghi ảnh được ghi trong cùng một giao dịch MySQL. Ảnh gốc nằm riêng trên đĩa.

## 4. Thiết kế cơ sở dữ liệu

Cơ sở dữ liệu `quan_ly_hoc_tap` gồm 10 bảng InnoDB, sử dụng `utf8mb4`. Mỗi bảng có khóa chính `id` kiểu `BIGINT UNSIGNED` tự tăng. [Tệp định nghĩa cơ sở dữ liệu](database/quan_ly_hoc_tap.sql) chứa đầy đủ kiểu dữ liệu, chỉ mục và ràng buộc.

![Sơ đồ quan hệ giữa 10 bảng dữ liệu StudentTrack](docs/quan-he-du-lieu.svg)

*Hình 2. Các bảng và trường dữ liệu chính. Mỗi mũi tên biểu diễn quan hệ một–nhiều từ bảng cha đến bảng con.*

### Từ điển dữ liệu rút gọn

| Bảng | Dữ liệu lưu trữ | Liên kết và ràng buộc chính |
| --- | --- | --- |
| `users` | Mã sinh viên, họ tên, email, mật khẩu đã băm | `student_code` và `email` đều duy nhất. |
| `academic_years` | Tên năm, mục tiêu CTXH và số ngày trường xác nhận | Tên năm không được trùng trong cùng một tài khoản. |
| `semesters` | Tên và thứ tự học kỳ | `term_no` từ 1 đến 3, không lặp trong cùng `academic_year_id`. |
| `courses` | Mã, tên môn, tín chỉ, điểm mục tiêu và điểm trường | Thuộc một `semester_id`. Điểm trường có thể để trống. |
| `grade_components` | Phương thức, trọng số trong môn, điểm trực tiếp và thứ tự hiển thị | Thuộc một `course_id`. Điểm chưa chấm có giá trị `NULL`. |
| `component_entries` | Tên lần đánh giá, ngày và điểm | Nhiều lần đánh giá cùng tham chiếu `component_id` của thành phần Multi. |
| `rubric_criteria` | Tên, trọng số và điểm từng tiêu chí | Liên kết với `component_id` của thành phần Rubric. |
| `social_activities` | Tên hoạt động, đơn vị tổ chức, ngày, số ngày và ghi chú | Khóa ngoại ghép `(academic_year_id, user_id)` buộc hoạt động và năm học thuộc cùng tài khoản. |
| `activity_evidences` | Tên tệp lưu trên đĩa, tên gốc và thời điểm tải lên | `activity_id` liên kết ảnh với hoạt động. |
| `todo_tasks` | Tiêu đề, mô tả, hạn, ưu tiên và trạng thái hoàn thành | Gắn trực tiếp với `user_id`. Có chỉ mục theo tài khoản, trạng thái và ngày đến hạn. |

### Dữ liệu lưu và dữ liệu tính toán

MySQL lưu điểm đầu vào, trọng số và mục tiêu. Backend tính điểm tổng kết, trạng thái và GPA khi truy vấn. Khi sửa điểm, ứng dụng có thể tính lại kết quả ở mọi cấp từ cùng dữ liệu gốc. Hàm `loadAcademicOverview` dùng `LEFT JOIN` để giữ cả năm học và học kỳ trống, sau đó nhóm theo ID để mỗi môn chỉ đóng góp tín chỉ một lần.

Các khóa ngoại dùng `ON DELETE CASCADE`. Xóa năm học sẽ xóa học kỳ, môn, điểm, hoạt động và bản ghi minh chứng của năm đó. Công việc cá nhân vẫn được giữ lại. Thao tác xóa dây chuyền trong MySQL không tự xóa tệp ảnh vật lý trên đĩa.

## 5. Quy tắc tính điểm và GPA

### Ba phương thức chấm điểm

Điểm dùng thang 10. Mỗi thành phần có trọng số lớn hơn 0%. Tổng trọng số đã phân bổ cho một môn, kể cả các phần chưa chấm, tối đa là 100%.

| Cách tính trên giao diện | Giá trị API | Khi nào thành phần có điểm |
| --- | --- | --- |
| Một điểm (Direct) | `direct` | Sau khi lưu điểm trực tiếp. |
| Nhiều lần (Multi) | `multi` | Từ lần đánh giá đầu tiên, lấy trung bình cộng các điểm đã nhập. |
| Theo tiêu chí (Rubric) | `rubric` | Khi mọi tiêu chí đã có điểm và tổng trọng số tiêu chí bằng 100%, lấy trung bình có trọng số. Mỗi bộ tiêu chí có thang 100% riêng. |

### Điểm đã tích lũy và điểm cần đạt

Gọi `W` là tổng trọng số đã chấm, tính theo phần trăm từ 0 đến 100, và `P = Σ(điểm thành phần × trọng số / 100)`. Chỉ các thành phần đã có điểm mới đóng góp vào `P` và `W`. **Điểm 0 vẫn được tính.**

| Chỉ số | Công thức | Điều kiện |
| --- | --- | --- |
| Điểm đã tích lũy (`temporaryScore`) | `P` | `W > 0` |
| Trung bình tạm thời (`completedAverage`) | `P × 100 / W` | `W > 0` |
| Điểm cần đạt (`requiredScore`) | `(điểm mục tiêu − P) × 100 / (100 − W)` | `W < 100` |
| Điểm tổng kết (`finalScore`) | `P` | `W = 100` |

Khi chưa chấm phần nào, điểm đã tích lũy và trung bình tạm thời là `null`, hiển thị **—**. Nếu điểm cần đạt nhỏ hơn hoặc bằng 0, giao diện hiển thị **Đã đạt**. Nếu vượt 10, giao diện hiển thị **Không khả thi**.

**Ví dụ với mục tiêu 7,50**

| Thành phần | Trọng số | Điểm | Đóng góp vào tổng kết |
| --- | --- | --- | --- |
| Chuyên cần | 10% | 8 | 0,80 |
| Bài tập | 20% | 7 | 1,40 |
| Giữa kỳ | 30% | 6 | 1,80 |
| Cuối kỳ | 40% | Chưa chấm | — |

Ba thành phần đã chấm chiếm **60%**, đóng góp **4,00** điểm. Trung bình tạm thời là `4 × 100 / 60 ≈ 6,67`. Để đạt mục tiêu, điểm cuối kỳ cần đạt `(7,50 − 4) × 100 / 40 = 8,75`. Nếu đạt đúng 8,75, môn được tổng kết ở mức 7,50 và chuyển sang trạng thái **Đạt mục tiêu**.

### Trạng thái môn học

- Khi chưa có điểm, môn ở trạng thái **Chưa đủ dữ liệu**.
- Khi đã có điểm và còn trọng số chưa chấm, trạng thái dựa trên **điểm cần đạt**. Dưới 7 là **Ổn**, từ 7 đến 8 là **Cần theo dõi**, trên 8 là **Cần cải thiện**. Hai nhóm sau được tính vào **Môn cần chú ý**.
- Khi đủ 100% trọng số đã chấm, môn được xếp **Đạt mục tiêu** nếu điểm tổng kết bằng hoặc cao hơn mục tiêu, hoặc **Chưa đạt mục tiêu** nếu thấp hơn. Cả hai nhóm đều được tính vào GPA và không còn thuộc nhóm cần chú ý.

### GPA theo tín chỉ

GPA học kỳ, GPA năm và GPA tích lũy toàn khóa đều dùng thang 10, tính theo công thức `Σ(điểm tổng kết × tín chỉ) / Σ(tín chỉ)` trên các môn đã tổng kết trong phạm vi tương ứng. Điểm nhà trường chỉ dùng để đối chiếu. Nếu chưa có môn nào tổng kết, GPA hiển thị **—**.

Ví dụ, môn A có 3 tín chỉ đạt 8 điểm, môn B có 2 tín chỉ đạt 6 điểm, môn C có 4 tín chỉ chưa tổng kết. GPA là `(8 × 3 + 6 × 2) / (3 + 2) = 7,20`. Trong 9 tín chỉ đăng ký, có 5 tín chỉ được dùng để tính GPA.

Trong bảng so sánh, **Môn đã tổng kết** và **Tín chỉ** hiển thị số đã tổng kết trên tổng số đăng ký. **Đạt mục tiêu** hiển thị số môn đạt mục tiêu trên số môn đã tổng kết.

## 6. Cài đặt và vận hành

### Chạy nhanh trên Windows

Nếu máy đã cấu hình StudentTrack với MySQL của WampServer, nhấp đúp [start.bat](start.bat). Khi API kết nối được MySQL và giao diện đã sẵn sàng, trình duyệt sẽ mở [StudentTrack](http://localhost:5173/). Nhấp đúp [stop.bat](stop.bat) khi dùng xong.

> **Máy đã có dữ liệu thì bỏ qua bước khởi tạo SQL.** Tệp `database/quan_ly_hoc_tap.sql` có lệnh `DROP TABLE`, sẽ xóa dữ liệu trong các bảng hiện có. Khi sao lưu, hãy xuất cơ sở dữ liệu `quan_ly_hoc_tap` và sao chép cả thư mục `backend/uploads/` chứa ảnh gốc.

- `start.bat` dùng dịch vụ `wampmysqld64`, cổng `5000` cho API và `5173` cho giao diện. Nếu dùng dịch vụ MySQL khác, xem [cách chạy thủ công](#chạy-thủ-công).
- Windows có thể yêu cầu quyền quản trị để bật hoặc tắt MySQL. Nếu MySQL đã chạy trước khi mở dự án, `stop.bat` sẽ giữ dịch vụ này hoạt động.
- Chạy `.\start.bat --no-browser` trong PowerShell để khởi động mà không mở trình duyệt. Giữ hai tệp `.bat` cùng thư mục và dừng dự án trước khi di chuyển hoặc dọn thư mục `.ttcn-run/`.

### Yêu cầu môi trường

- **Node.js** phiên bản 20.x hoặc từ 22 trở lên, kèm npm.
- **MySQL Server 8.0 trở lên**, cài độc lập hoặc qua WampServer.
- Trình duyệt hiện đại như Chrome hoặc Edge.

Chạy các lệnh PowerShell từ thư mục gốc chứa `README.md`. Với Bash, dùng `npm` thay cho `npm.cmd` và sao chép tệp cấu hình bằng `cp -n backend/.env.example backend/.env`.

### Chuẩn bị cơ sở dữ liệu

Bật MySQL rồi chọn tệp phù hợp với tình trạng dữ liệu.

| Tình trạng | Thao tác trong MySQL Workbench |
| --- | --- |
| Cài mới, chưa có dữ liệu cần giữ | Mở và chạy [quan_ly_hoc_tap.sql](database/quan_ly_hoc_tap.sql) để tạo cơ sở dữ liệu `quan_ly_hoc_tap` cùng 10 bảng, bao gồm `todo_tasks`. |
| Đã dùng StudentTrack và chỉ thiếu bảng `todo_tasks` | Sao lưu trước, sau đó chỉ chạy [001_create_todo_tasks.sql](database/migrations/001_create_todo_tasks.sql). |
| Đã có đủ bảng | Bỏ qua bước này và kiểm tra cấu hình kết nối. |

Nếu dùng MySQL CLI, chạy `mysql -u root -p` từ thư mục gốc rồi chọn **một** lệnh phù hợp tại dấu nhắc `mysql>`.

- **Chỉ khi cài mới** dùng `source database/quan_ly_hoc_tap.sql`.
- **Khi chỉ thiếu bảng công việc** dùng `source database/migrations/001_create_todo_tasks.sql`.

### Cài thư viện và cấu hình

Cài thư viện theo hai tệp `package-lock.json` và tạo cấu hình backend nếu chưa có.

```powershell
npm.cmd --prefix backend ci
npm.cmd --prefix frontend ci
if (-not (Test-Path .\backend\.env)) {
    Copy-Item .\backend\.env.example .\backend\.env
}
```

Mở `backend/.env` và điền tài khoản MySQL theo [mẫu cấu hình](backend/.env.example). Khi cài mới, chạy lệnh sau rồi dùng chuỗi kết quả để thay giá trị mẫu của `JWT_SECRET`. Giữ kín thông tin trong `.env` và không đưa tệp này lên Git.

```powershell
node -e "console.log(require('node:crypto').randomBytes(32).toString('hex'))"
```

| Biến trong `backend/.env` | Giá trị hoặc cách thiết lập |
| --- | --- |
| `DB_HOST`, `DB_PORT` | Mặc định là `127.0.0.1` và `3306`. |
| `DB_USER`, `DB_PASSWORD` | Tên đăng nhập và mật khẩu của tài khoản MySQL có quyền truy cập cơ sở dữ liệu. |
| `DB_NAME` | `quan_ly_hoc_tap` theo tệp SQL của dự án. |
| `PORT` | Cổng API, mặc định là `5000`. |
| `CLIENT_URL` | Địa chỉ giao diện được phép gọi API, mặc định là `http://localhost:5173`. |
| `JWT_SECRET` | Khóa dùng để ký và xác thực JWT. |
| `JWT_EXPIRES_IN` | Thời hạn đăng nhập, tùy chọn, mặc định là `1d`. |

Frontend mặc định gọi `http://localhost:5000/api`. Nếu đổi địa chỉ backend, đặt `VITE_API_URL` trong `frontend/.env`, bao gồm phần `/api` ở cuối. Nếu đổi địa chỉ giao diện, cập nhật `CLIENT_URL` ở backend cho khớp với địa chỉ trên trình duyệt. Khởi động lại sau khi sửa cấu hình.

Sau khi cấu hình, dùng [start.bat](start.bat) với WampServer và các cổng mặc định hoặc chạy thủ công theo hướng dẫn bên dưới.

### Chạy thủ công

Giữ MySQL hoạt động và mở hai cửa sổ terminal tại thư mục gốc.

**Terminal 1** chạy backend với Nodemon.

```powershell
npm.cmd --prefix backend run dev
```

Mở [trang kiểm tra kết nối](http://localhost:5000/api/health). Phản hồi `{"success":true,"message":"API và MySQL đang hoạt động."}` cho biết API đã thực hiện được truy vấn `SELECT 1`. Bước này chưa kiểm tra các bảng nghiệp vụ.

**Terminal 2** chạy giao diện với Vite.

```powershell
npm.cmd --prefix frontend run dev
```

Mở [http://localhost:5173](http://localhost:5173/) và nhấn `Ctrl+C` trong từng terminal khi muốn dừng. Để chạy backend không tự tải lại khi sửa mã, dùng `npm.cmd --prefix backend start`.

### Khi gặp lỗi khởi động

| Dấu hiệu | Cách kiểm tra |
| --- | --- |
| `start.bat` báo thiếu `node_modules` | Chạy lại lệnh `ci` cho thư mục được báo thiếu. |
| Cổng `5000` hoặc `5173` đang được dùng | Nếu đã mở dự án bằng `start.bat`, dùng `stop.bat` trước khi chuyển sang chạy thủ công. Kiểm tra ứng dụng đang dùng cổng nếu lỗi vẫn còn. |
| API chưa kết nối được MySQL | Kiểm tra dịch vụ MySQL, thông tin `DB_*` và nhật ký `.ttcn-run/backend.err.log` khi dùng `start.bat`. |
| API hoạt động nhưng trình duyệt báo lỗi CORS | Đối chiếu `CLIENT_URL` với địa chỉ giao diện, kể cả tên máy và cổng. Kiểm tra `VITE_API_URL`. |
| Báo không tìm thấy giao diện sau khi sửa mã | Mở [giao diện](http://localhost:5173/) và kiểm tra nhật ký `.ttcn-run/frontend.err.log`. Bản `start.bat` hiện tại nhận cả `/src/main.jsx` và đường dẫn có tham số thời gian `?t=...` của Vite. |
| Sửa giao diện nhưng không thấy thay đổi | Khi Vite không khởi động được ở chế độ phát triển, `start.bat` có thể chuyển sang chạy bản build từ `frontend/dist/`. Xem `.ttcn-run/frontend.err.log` rồi dừng và mở lại dự án để cập nhật. |

## 7. Kiểm thử và kết quả

### Kết quả đã kiểm tra

Bộ kiểm thử backend sử dụng `node:test`. Các bài kiểm thử controller và tổng hợp năm học mô phỏng truy vấn MySQL, vì vậy có thể chạy khi MySQL đang tắt.

| Nhóm | Nội dung kiểm tra | Kết quả |
| --- | --- | --- |
| [Tính điểm](backend/tests/grade.service.test.js) | Giới hạn trọng số, Multi, Rubric, điểm 0, điểm chưa có, mục tiêu, trạng thái và GPA theo tín chỉ | 14/14 đạt |
| [Tổng hợp nhiều năm](backend/tests/academic-overview.test.js) | Tên năm, thứ tự sắp xếp, dữ liệu trống và GPA không bị tính lặp | 5/5 đạt |
| [Chi tiết môn và học kỳ](backend/tests/academic.controller.test.js) | Dữ liệu điểm nhất quán giữa chi tiết môn, danh sách môn và tổng hợp học kỳ | 1/1 đạt |
| Build frontend | Vite biên dịch mã React và tạo tài nguyên triển khai | Thành công |
| Khởi động riêng frontend | Dùng hàm `Start-Server` trong `start.bat` để mở Vite khi cổng 5173 đang trống, sau đó kiểm tra lại cùng phiên | Cả hai lần đều nhận diện được `/src/main.jsx` |
| Khởi chạy trên Windows | Chạy lại `start.bat --no-browser` khi Vite thêm `?t=...` vào đường dẫn `main.jsx` | Backend và frontend đều sẵn sàng |
| Kết nối MySQL | Gọi `GET /api/health` khi dịch vụ đang chạy | HTTP 200, `success: true` |
| Giao diện trên Chrome | Mở `/` khi chưa đăng nhập và mở `/register` | Hiển thị biểu mẫu đăng nhập và đăng ký |

**Tổng cộng 20/20 kiểm thử backend tự động đạt.** Các lần kiểm tra build, khởi động, kết nối và hiển thị được ghi riêng. Có thể chạy lại hai lệnh sau từ thư mục gốc để lấy kết quả mới khi thay đổi mã.

```powershell
npm.cmd --prefix backend test
npm.cmd --prefix frontend run build
```

Để xem bản build trong `frontend/dist/`, giữ backend hoạt động, dừng Vite dev và chạy `npm.cmd --prefix frontend run preview -- --port 5173 --strictPort`.

### Kịch bản kiểm thử tích hợp đề xuất

Các tình huống dưới đây cần thực hiện với tài khoản và dữ liệu thử trên MySQL. Cột cuối là kết quả mong đợi.

| Mã | Thao tác | Kết quả mong đợi |
| --- | --- | --- |
| TC01 | Đăng ký hai lần với cùng email hoặc mã sinh viên | Lần thứ hai bị từ chối với HTTP 409. |
| TC02 | Đã phân bổ 30%, thử thêm 71% rồi thêm 70% | Từ chối 71%, chấp nhận 70%. |
| TC03 | Tạo Rubric có hai tiêu chí 40% và 60%. Chấm lần lượt 8 và 9. | Chưa tính khi thiếu điểm. Sau khi lưu đủ, điểm thành phần bằng 8,60. |
| TC04 | Tạo hoạt động 1,5 ngày có 2 ảnh, thêm hoạt động 1 ngày không có ảnh | Có 2 hoạt động và 1,5 ngày có minh chứng. |
| TC05 | Thử chọn ảnh quá 5 MB, 6 ảnh hoặc tệp có nội dung sai định dạng | Từ chối dữ liệu vi phạm, không tạo bản ghi minh chứng tương ứng. |
| TC06 | Dùng hai tài khoản thử để kiểm tra quyền đọc môn và ảnh của nhau | Tài khoản thứ hai không đọc được chi tiết môn hoặc nội dung ảnh của tài khoản thứ nhất. |
| TC07 | Tạo việc đã quá hạn, đánh dấu hoàn thành rồi lọc **Hoàn thành** | Công việc hiển thị trong bộ lọc tương ứng và bỏ nhãn quá hạn. |

## 8. Đánh giá và hướng phát triển

### Kết quả đạt được

Ứng dụng cho phép theo dõi một môn từ khi chưa có điểm đến khi tổng kết, đồng thời tổng hợp GPA theo tín chỉ ở ba cấp. Sinh viên có thể dùng điểm cần đạt để lập kế hoạch cho phần còn lại của môn, đối chiếu số ngày CTXH bằng ảnh và theo dõi công việc trong cùng một tài khoản.

### Hạn chế và đề xuất

| Hạn chế hiện tại | Hướng phát triển đề xuất |
| --- | --- |
| Điểm và số ngày trường xác nhận do sinh viên tự nhập. | Bổ sung nhập dữ liệu từ tệp có bước xem trước và kiểm tra trùng lặp. |
| Chỉ đính kèm ảnh khi tạo hoạt động. Xóa năm học có thể để lại ảnh trên đĩa. | Cho phép bổ sung ảnh khi chỉnh sửa và xử lý tệp liên quan khi xóa năm. |
| Lời nhắc trên thẻ **Môn cần chú ý** ghi ngưỡng 5 và 7, khác với logic tính điểm. | Dùng chung ngưỡng 7 và 8 giữa giao diện, dịch vụ tính điểm và các bài kiểm thử. |
| Bộ kiểm thử tự động tập trung vào nghiệp vụ học tập. | Bổ sung kiểm thử tích hợp cho xác thực, phân quyền, tải ảnh và công việc cá nhân. |

## Phụ lục A. Danh sách API

Địa chỉ mặc định là `http://localhost:5000/api`. Các đường dẫn dưới đây tính từ `/api`. Ba thao tác công khai là kiểm tra kết nối, đăng ký và đăng nhập. Với các thao tác còn lại, gửi `Authorization: Bearer <token>`, lấy `token` từ `data.token` trong phản hồi đăng nhập. Backend xác định tài khoản từ JWT.

Phản hồi JSON có trường `success` và có thể kèm `message`, `data`. API đọc ảnh trả nội dung tệp. Các mã lỗi thường gặp gồm `400` khi dữ liệu không hợp lệ, `401` khi phiên đăng nhập không hợp lệ, `404` khi không tìm thấy tài nguyên và `409` khi dữ liệu bị trùng.

| Phương thức | Đường dẫn | Chức năng |
| --- | --- | --- |
| GET | `/health` | Kiểm tra API và kết nối MySQL |
| POST | `/auth/register` | Đăng ký |
| POST | `/auth/login` | Đăng nhập và nhận JWT |
| GET | `/auth/me` | Xem tài khoản hiện tại |
| GET, POST | `/years` | Liệt kê, tạo năm học |
| PUT, DELETE | `/years/:id` | Sửa, xóa năm học |
| GET | `/years/overview` | Tổng hợp theo học kỳ, năm và toàn khóa |
| GET, POST | `/years/:yearId/semesters` | Liệt kê, tạo học kỳ |
| PUT, DELETE | `/semesters/:id` | Sửa, xóa học kỳ |
| GET | `/semesters/:id/summary` | Xem GPA và trạng thái các môn trong học kỳ |
| GET, POST | `/semesters/:semesterId/courses` | Liệt kê, tạo môn |
| GET, PUT, DELETE | `/courses/:id` | Xem chi tiết, sửa, xóa môn |
| POST | `/courses/:courseId/components` | Tạo thành phần điểm |
| PUT, DELETE | `/components/:id` | Sửa tên và trọng số, xóa thành phần |
| PUT | `/components/:id/score` | Lưu điểm trực tiếp |
| POST | `/components/:id/entries` | Thêm lần đánh giá |
| PUT, DELETE | `/entries/:id` | Sửa, xóa lần đánh giá |
| POST | `/components/:id/criteria` | Thêm tiêu chí |
| PUT, DELETE | `/criteria/:id` | Cập nhật tên và điểm, xóa tiêu chí |
| GET | `/years/:yearId/activities` | Liệt kê hoạt động của năm |
| POST | `/activities` | Tạo hoạt động, gửi `multipart/form-data` với `academic_year_id`, `title`, `activity_date`, `days` và ảnh tùy chọn trong `evidences` |
| PUT, DELETE | `/activities/:id` | Sửa thông tin, xóa hoạt động |
| GET | `/years/:yearId/social-summary` | Tổng hợp ngày CTXH |
| GET | `/activities/:id/evidences` | Liệt kê ảnh minh chứng |
| GET | `/evidences/:evidenceId/file` | Đọc ảnh của tài khoản hiện tại |
| DELETE | `/evidences/:evidenceId` | Xóa ảnh minh chứng |
| GET, POST | `/todos` | Liệt kê, tạo công việc |
| PUT, DELETE | `/todos/:id` | Cập nhật, xóa công việc |

## Phụ lục B. Cấu trúc mã nguồn

```text
DoAn_TTCN/
├── backend/
│   ├── src/
│   │   ├── config/          Kết nối MySQL
│   │   ├── controllers/     Xử lý yêu cầu theo từng chức năng
│   │   ├── middlewares/     Xác thực và xử lý lỗi
│   │   ├── routes/          Khai báo API
│   │   ├── services/        Tính điểm, quản lý môn và tổng hợp nhiều năm
│   │   ├── utils/           Kiểm tra dữ liệu và hỗ trợ phản hồi HTTP
│   │   └── server.js        Khởi tạo Express
│   ├── tests/               Kiểm thử backend
│   └── uploads/             Ảnh minh chứng
├── frontend/src/
│   ├── components/          Thành phần giao diện dùng lại
│   ├── pages/               Các màn hình
│   ├── services/            Cấu hình Axios
│   ├── styles/              CSS giao diện
│   ├── utils/               Định dạng điểm và trạng thái
│   ├── App.jsx              Điều hướng và kiểm tra phiên
│   └── main.jsx             Khởi tạo React
├── database/                Tệp SQL khởi tạo và thư mục migrations
├── docs/                    Sơ đồ kiến trúc và cơ sở dữ liệu
├── start.bat                Khởi động trên Windows
└── stop.bat                 Dừng phiên chạy trên Windows
```

Để theo dõi một thao tác, tìm trang trong [App.jsx](frontend/src/App.jsx), xem lời gọi qua [api.js](frontend/src/services/api.js) rồi tra [định tuyến Express](backend/src/routes/index.js). [Middleware xác thực](backend/src/middlewares/auth.js) cung cấp `req.user.id` cho các truy vấn cá nhân.

| Chức năng | Giao diện | Xử lý ở backend |
| --- | --- | --- |
| Tài khoản | [Auth.jsx](frontend/src/pages/Auth.jsx) | [auth.controller.js](backend/src/controllers/auth.controller.js) |
| Năm học, học kỳ, môn học | [Study.jsx](frontend/src/pages/Study.jsx), [StudyPeriods.jsx](frontend/src/components/StudyPeriods.jsx) | [academic.controller.js](backend/src/controllers/academic.controller.js) |
| So sánh nhiều năm | [YearOverview.jsx](frontend/src/components/YearOverview.jsx) | [academic-overview.service.js](backend/src/services/academic-overview.service.js) |
| Trọng số và điểm | [GradeSummary.jsx](frontend/src/components/GradeSummary.jsx) | [course.service.js](backend/src/services/course.service.js), [grade.service.js](backend/src/services/grade.service.js) |
| Tổng quan học kỳ | [Dashboard.jsx](frontend/src/pages/Dashboard.jsx), [Charts.jsx](frontend/src/components/Charts.jsx) | `semesterSummary` gọi `summarizeSemester` để tính GPA |
| Hoạt động và minh chứng | [Social.jsx](frontend/src/pages/Social.jsx) | [social.controller.js](backend/src/controllers/social.controller.js) |
| Công việc cá nhân | [Todo.jsx](frontend/src/pages/Todo.jsx) | [todo.controller.js](backend/src/controllers/todo.controller.js) |

Để tra cứu logic sửa trọng số, tìm `availableWeight` trong `Study.jsx` rồi theo luồng `PUT /api/components/:id` → `editComponent` → `updateComponent` → `validateWeight`.

Dự án có [cấu hình Prettier](.prettierrc.json) dùng hai dấu cách mỗi cấp thụt lề và độ dài dòng mục tiêu 100 ký tự.

## Phụ lục C. Chuẩn bị báo cáo Word

Có thể dùng các mục 1–2 cho phần phân tích yêu cầu, mục 3–5 cho phần thiết kế và thuật toán, mục 6–7 cho phần triển khai và kiểm thử, mục 8 cho kết luận. Danh sách API và tệp mã nguồn phù hợp với phần phụ lục.

### Hình minh họa

Hai tệp [kiến trúc hệ thống](docs/kien-truc.svg) và [quan hệ dữ liệu](docs/quan-he-du-lieu.svg) nằm trong thư mục `docs/`. Trong Word, chọn **Chèn → Ảnh → Thiết bị này** để đưa từng sơ đồ vào báo cáo. Dùng tài khoản thử khi chụp giao diện và ẩn thông tin cá nhân.

| Hình gợi ý | Nội dung cần thể hiện |
| --- | --- |
| Hình 3. Đăng ký và đăng nhập | Các trường bắt buộc, thông báo khi dữ liệu chưa hợp lệ. |
| Hình 4. Tổng quan học kỳ | GPA, tín chỉ, số môn cần chú ý và hai biểu đồ. |
| Hình 5. Quản lý điểm môn học | Điểm đã tích lũy, trung bình tạm thời và điểm cần đạt khi đã chấm 60%. |
| Hình 6. So sánh kết quả học tập | Hai năm đã có GPA, mức thay đổi và số tín chỉ đã tổng kết. |
| Hình 7. Đối chiếu ngày CTXH | Số ngày có minh chứng, số ngày trường xác nhận và lịch sử hoạt động. |
| Hình 8. Quản lý công việc | Công việc có hạn, mức ưu tiên và bộ lọc hoàn thành. |
| Hình 9. Kết quả kiểm thử | Kết quả chạy `npm.cmd --prefix backend test` với số bài đạt và không đạt. |
