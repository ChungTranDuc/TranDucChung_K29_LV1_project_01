# DE | Project 01 - Level 1 — Linux CMD Project

**Học viên:** Tran Duc Chung — **Khoá:** K29
**File code:** `TranDucChung_K29_LV1_project_01.sh`
**Dữ liệu:** [tmdb-movies.csv](https://raw.githubusercontent.com/yinghaoz1/tmdb-movie-dataset-analysis/master/tmdb-movies.csv), gồm 10.866 dòng và 21 cột
**Công cụ:** chỉ dùng bash và các lệnh Linux có sẵn (`curl`, `tr`, `awk`, `sort`, `cut`, `uniq`, `grep`, `head`, `tail`, `wc`), không dùng Python hay thư viện ngoài.

## Cách chạy

```bash
bash TranDucChung_K29_LV1_project_01.sh | tee ket_qua.txt
```

Script tự tải dữ liệu nếu chưa có, làm sạch dữ liệu, rồi trả lời lần lượt 8 câu.

| File | Nội dung |
|---|---|
| `output/cau1_sap_xep_ngay_giam_dan.tsv` | Câu 1: phim sắp xếp theo ngày phát hành, mới nhất trước |
| `output/cau2_diem_tren_7_5.tsv` | Câu 2: các phim có điểm trung bình trên 7.5 |
| `ket_qua.txt` | Toàn bộ kết quả in ra màn hình của câu 1–8 |

## Data Profiling: vì sao phải làm sạch trước

| # | Vấn đề | Cách phát hiện | Cách xử lý |
|---|---|---|---|
| 1 | Có dấu phẩy nằm bên trong ô (cột `overview`) | `awk -F','` đếm số cột: mỗi dòng ra một số khác nhau, từ 21 đến hơn 28 | Viết awk đọc từng ký tự, nhận biết ngoặc kép để tách cột đúng, rồi đổi sang định dạng TSV (ngăn cách bằng Tab) |
| 2 | 12 ô bị xuống dòng giữa chừng | `wc -l` đếm được 10.879 dòng, trong khi chỉ có 10.866 phim | Ghép các dòng lại khi số dấu ngoặc kép trên dòng là số lẻ |
| 3 | Cuối dòng có ký tự `\r` kiểu Windows | `cat -v` hiện ra `^M` | `tr -d '\r'` |
| 4 | 3 ô có sẵn ký tự Tab | `grep -c $'\t'` | `tr '\t' ' '` |
| 5 | 1 dòng bị trùng (phim TEKKEN) | `cut -f1 \| sort \| uniq -d` | `awk '!seen[$0]++'` |
| 6 | Năm chỉ có 2 chữ số (`6/9/15`) | Xem trực tiếp cột `release_date` | Lấy năm đủ 4 chữ số từ cột `release_year` |
| 7 | 6.016 phim có doanh thu bằng 0, 5.696 phim có kinh phí bằng 0 | `awk '$5==0'` | Coi là thiếu dữ liệu, loại ra khi tìm phim có doanh thu thấp nhất |

Sau khi làm sạch, lệnh kiểm tra `awk -F'\t' '{print NF}' movies.tsv | sort | uniq -c` trả về `10866 21`: mọi dòng đều đủ 21 cột (gồm 10.865 phim và 1 dòng tiêu đề).

## Kết quả

| Câu | Kết quả |
|---|---|
| 1 | Đã lưu ra file. Phim mới nhất là Martyrs (31/12/2015), cũ nhất phát hành năm 1960 |
| 2 | Có 350 phim điểm trên 7.5, đã lưu ra file |
| 3 | Doanh thu cao nhất: **Avatar**, 2.781.505.847. Thấp nhất (không tính các phim doanh thu bằng 0): **Shattered Glass** và **Mallrats**, cùng mức 2 |
| 4 | Tổng doanh thu: **432.719.225.875** |
| 5 | Lợi nhuận cao nhất: Avatar, Star Wars: The Force Awakens, Titanic, Jurassic World, Furious 7, The Avengers, Harry Potter and the Deathly Hallows: Part 2, Avengers: Age of Ultron, Frozen, The Net |
| 6 | Đạo diễn nhiều phim nhất: **Woody Allen** (46 phim). Diễn viên đóng nhiều phim nhất: **Robert De Niro** (72 phim) |
| 7 | Có 20 thể loại. Nhiều nhất là Drama (4.760 phim), sau đó là Comedy (3.793), Thriller (2.907), Action (2.384)… Chi tiết xem trong `ket_qua.txt` |

## Câu 8: Ý tưởng phân tích thêm (đã chạy trong script)

1. **Chất lượng dữ liệu:** 55% số phim thiếu doanh thu. Mọi số liệu về tiền chỉ đại diện cho khoảng 35% số phim có đủ cả kinh phí và doanh thu.
2. **Doanh thu so với kinh phí theo thể loại:** Animation thu về 3,34 lần kinh phí, Family 3,25 lần. Thấp nhất là Western, 1,65 lần.
3. **Tỷ lệ phim lỗ:** 27,8% số phim (1.072/3.854) có doanh thu thấp hơn kinh phí.
4. **Đạo diễn có điểm trung bình cao nhất** (từ 5 phim trở lên): Christopher Nolan 7,58, Quentin Tarantino 7,52, Stanley Kubrick 7,39.
5. **Số phim theo thập kỷ:** phim tập trung nhiều từ năm 2000 trở đi.
6. **Hướng phân tích tiếp theo:** xếp hạng theo doanh thu đã điều chỉnh lạm phát (`revenue_adj`), tìm tháng phát hành cho doanh thu cao nhất, theo dõi điểm trung bình qua các thập kỷ.

## Kiểm chứng kết quả

- Tổng doanh thu được tính lại bằng một công cụ độc lập (thư viện CSV của Python) và ra cùng con số 432.719.225.875.
- Cộng tổng doanh thu theo từng thập kỷ cũng ra đúng con số trên.
- Chương trình làm sạch được thử trên một file mẫu nhỏ có đủ các lỗi (dấu phẩy trong ô, ngoặc kép, ô xuống dòng, dòng trùng) và cho đúng kết quả đã biết trước.
- Lưu ý: nếu không loại dòng trùng TEKKEN, tổng doanh thu sẽ là 432.720.192.875, nhiều hơn đúng 967.000 là doanh thu của TEKKEN.
