# 13. MA TRẬN TRUY VẾT

Trạng thái: Hoàn thiện theo quyền quyết định được giao. Chưa có kết quả kiểm thử.

PB-01 đến PB-10 tương ứng OBJ-01 đến OBJ-10. OBJ-11 và OBJ-12 là mục tiêu kỹ thuật. Mỗi UC có ca kiểm tra TC cùng số. Quyền xem và thao tác theo ma trận phân quyền.

| UC | FR | OBJ | BR trực tiếp | DR (mã số) | Kiểm tra |
|---|---|---|---|---|---|
| UC-01 | FR-33 | OBJ-10 | — | 23 | TC-01 |
| UC-02 | FR-33 | OBJ-10 | — | 23 | TC-02 |
| UC-03 | FR-34 | OBJ-10 | — | 23,24 | TC-03 |
| UC-04 | FR-34, FR-35 | OBJ-10 | — | 23,24 | TC-04 |
| UC-05 | FR-35 | OBJ-10 | — | 24 | TC-05 |
| UC-06 | FR-36 | OBJ-11 | — | 01–24 | TC-06 |
| UC-07 | FR-01, FR-02 | OBJ-01 | BR-01, BR-02, BR-05 | 01,02 | TC-07 |
| UC-08 | FR-03 | OBJ-02 | — | 03 | TC-08 |
| UC-09 | FR-04 | OBJ-02 | BR-03, BR-05 | 03,04 | TC-09 |
| UC-10 | FR-05 | OBJ-02 | BR-04 | 04 | TC-10 |
| UC-11 | FR-10 | OBJ-03 | BR-05 | 05 | TC-11 |
| UC-12 | FR-06, FR-07 | OBJ-05 | BR-07, BR-12 | 02,04,06,07,09 | TC-12 |
| UC-13 | FR-08 | OBJ-05 | BR-12 | 01,04,08 | TC-13 |
| UC-14 | FR-08, FR-09 | OBJ-05 | BR-11, BR-12 | 04,06,07,08 | TC-14 |
| UC-15 | FR-11, FR-12 | OBJ-03, OBJ-05 | BR-06, BR-07, BR-10, BR-13, BR-14 | 02,04–07,09–11,23 | TC-15 |
| UC-16 | FR-14, FR-15 | OBJ-03, OBJ-05 | BR-06, BR-07, BR-13, BR-15, BR-16, BR-17 | 02,04,06,07,09,12,13,23 | TC-16 |
| UC-17 | FR-13, FR-16 | OBJ-03 | — | 10–13 | TC-17 |
| UC-18 | FR-17 | OBJ-04 | BR-18, BR-19 | 02,04,06,07,14,15 | TC-18 |
| UC-19 | FR-18 | OBJ-04, OBJ-05 | BR-06, BR-07, BR-09, BR-10, BR-17, BR-19, BR-20, BR-22 | 06,07,09,14,15 | TC-19 |
| UC-20 | FR-19 | OBJ-04, OBJ-05 | BR-07, BR-10, BR-21, BR-22, BR-23 | 06,07,09,14–16 | TC-20 |
| UC-21 | FR-20 | OBJ-04 | BR-07, BR-10, BR-21, BR-23 | 06,07,09,14–16 | TC-21 |
| UC-22 | FR-21 | OBJ-06 | BR-08, BR-24, BR-25 | 04,06,07,17,18,20 | TC-22 |
| UC-23 | FR-22, FR-27 | OBJ-05, OBJ-06, OBJ-08 | BR-06, BR-07, BR-08, BR-09, BR-10, BR-17, BR-24, BR-25, BR-26, BR-27, BR-28, BR-30, BR-31, BR-35 | 04,06,07,09,17–21,23 | TC-23 |
| UC-24 | FR-23 | OBJ-06 | — | 17–19 | TC-24 |
| UC-25 | FR-24 | OBJ-05, OBJ-06, OBJ-08 | BR-07, BR-10, BR-28, BR-36, BR-37, BR-38, BR-39, BR-40 | 06,07,09,17–23 | TC-25 |
| UC-26 | FR-25, FR-26 | OBJ-07 | BR-29 | 17,20,21 | TC-26 |
| UC-27 | FR-28 | OBJ-08 | BR-30, BR-32, BR-34, BR-35 | 17,20,21 | TC-27 |
| UC-28 | FR-29 | OBJ-08 | BR-33 | 20,21 | TC-28 |
| UC-29 | FR-30, FR-32 | OBJ-09 | — | 17–22 | TC-29 |
| UC-30 | FR-31 | OBJ-09 | BR-12, BR-22 | 02,04,06–16 | TC-30 |

## Truy vết các quyết định bổ sung

Các mã DBT dẫn đến [kế hoạch kiểm tra CSDL](../design/04-database-validation-plan.md). Các ca dưới đây chưa chạy.

| Quyết định | Use Case | FR liên quan | BR liên quan | DR liên quan | Kiểm tra |
|---|---|---|---|---|---|
| DEC-49 | UC-12, UC-15, UC-16, UC-19, UC-20, UC-21, UC-23, UC-25 | FR-07, FR-11, FR-12, FR-15, FR-18, FR-19, FR-22, FR-24 | BR-07, BR-09, BR-10 | 06,07,09–11,13–15,18,22 | TC-12, TC-15, TC-16, TC-19, TC-20, TC-23, TC-25, DBT-26 đến DBT-28 |
| DEC-50 | UC-18, UC-19, UC-20, UC-21 | FR-17, FR-18, FR-19, FR-20 | BR-19, BR-21, BR-23 | 06,07,14–16 | TC-18 đến TC-21, DBT-29, DBT-30 |
| DEC-51 | UC-25 | FR-24 | BR-36, BR-37, BR-39, BR-40 | 17,19,20–22 | TC-25, DBT-18, DBT-19, DBT-31 |
| DEC-52 | UC-23, UC-25 | FR-22, FR-24, FR-27 | BR-27, BR-28, BR-35, BR-40 | 17,19,21–23 | TC-23, TC-25, DBT-32 đến DBT-34 |
| DEC-53 | UC-12, UC-13, UC-14, UC-30 | FR-06, FR-08, FR-31 | BR-08, BR-12, BR-22 | 06–08,14,15 | TC-12 đến TC-14, TC-30, DBT-35 |

## Yêu cầu phi chức năng

| NFR | OBJ | Kiểm tra |
|---|---|---|
| NFR-01 | OBJ-05, OBJ-11 | TN-01 |
| NFR-02 | OBJ-05, OBJ-11 | TN-02 |
| NFR-03 | OBJ-05, OBJ-11 | TN-03 |
| NFR-04 | OBJ-10 | TN-04 |
| NFR-05 | OBJ-10 | TN-05 |
| NFR-06 | OBJ-10 | TN-06 |
| NFR-07 | OBJ-10 | TN-07 |
| NFR-08 | OBJ-11 | TN-08 |
| NFR-09 | OBJ-11 | TN-09 |
| NFR-10 | OBJ-11 | TN-10 |
| NFR-11 | OBJ-11 | TN-11 |
| NFR-12 | OBJ-12 | TN-12 |
| NFR-13 | OBJ-12 | TN-13 |
| NFR-14 | OBJ-12 | TN-14 |
| NFR-15 | OBJ-12 | TN-15 |

PER-01 đến PER-15 áp dụng theo ma trận phân quyền; kiểm tra TP-01 đến TP-10. OBJ-12 áp dụng cho toàn bộ chức năng chạy trên ứng dụng thật, trừ công việc quản trị có thể dùng công cụ. Liên kết bảng, SQL và mã nguồn bổ sung sau khi thiết kế.
