> Mốc trước 021. Xem [nâng cấp](Migration-021.md) và [lược đồ hiện hành](Luoc-do-quan-he-021.md).

# Đối chiếu phiên bản Core 020

[SRS v1.0](../../requirements/SRS-v1.0.md) là nguồn yêu cầu. [Dự thảo 16](../../requirements/16-core-scope-proposal.md) và [17](../../requirements/17-core-business-rules-proposal.md) mô tả cách thu gọn. [PDF mới](../../design/Retail_Core_Tong_hop_toan_bo_Use_Case%20%281%29.pdf) là bản tham chiếu Core. [Bảng đối chiếu](08-srs-core-gap-analysis.md) lưu vết 30 UC, 18 CORE và DR. Các mã CBR dưới đây giữ trạng thái dự thảo.

| UC và CORE | Quy tắc | Bảng và cơ chế SQL | Báo cáo, giới hạn |
|---|---|---|---|
|CORE-04|CBR-01/02|CHI_NHANH và UNIQUE trên KHO_HANG.MaChiNhanh|Ch.3. Giới hạn tối đa một kho, kiểm tra quy trình để bảo đảm có kho.|
|CORE-06|CBR-03/04|HANG_HOA, HANG_HOA_HISTORY và fn_GiaTaiThoiDiem|Ch.3,6. Đối chiếu UTC, không dùng giá hiện hành cho chứng từ cũ.|
|UC-12/17 → CORE-08|CBR-07|TON_KHO, BIEN_DONG_KHO và Q18|Ch.3,5. Số dư cần khớp sổ.|
|UC-15/16 → CORE-09/10|CBR-08–11|PHIEU_NHAP, PHIEU_XUAT, thủ tục 003/004|Ch.6,7. Kiểm tra xác nhận, tồn và 51005. Chưa theo lô FEFO.|
|UC-18–21 → CORE-11–13|CBR-12–15|PHIEU_CHUYEN_KHO, CHENH_LECH_CHUYEN_KHO và 005|Ch.2,7. Phạm vi xử lý thiếu, thừa cần xác nhận.|
|UC-22–24 → CORE-14/15|CBR-16–19|HOA_DON, CHI_TIET_HOA_DON, THANH_TOAN và 006|Ch.4,6. Bán thiếu hàng báo 51205. Thanh toán giả lập.|
|UC-26/28 → CORE-16|CBR-20–22|KHACH_HANG, LICH_SU_DIEM, trigger 007 và Q19|Ch.4,5. Tích điểm, ngoài phạm vi đổi điểm.|
|UC-29/30 → CORE-17/18|CBR-24|Báo cáo web có phạm vi. Q04 là truy vấn phân tích riêng|Ch.5,7. Không quy lỗi của Q04 cho giao diện.|

## Quyết định còn mở

UC-05/06 xử lý kỹ thuật. UC-13/14, UC-25 và UC-27 ngoài trình diễn. BR-07–12 về lô, BR-18–23 về chênh lệch và DR-04 về hạn dùng cần đối chiếu trước khi chốt. Giữ nguyên tài liệu SRS đã duyệt. Không quy đổi các khác biệt thành kết quả PASS.
