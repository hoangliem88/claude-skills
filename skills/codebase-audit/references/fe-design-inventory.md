# Frontend Design Inventory — Cách quét Component & Design của FE

Dùng ở Pha 1 khi audit repo Frontend (đặc biệt khi dự án làm UI mới không có Figma).
Mục tiêu: lập catalog đủ để gán "màn hình mẫu" và để dev tái dùng đúng.

## 1. Xác định nền tảng UI

```bash
# Thư viện UI / design system trong dependencies
grep -iE '"(@mui|@material-ui|antd|@ant-design|@chakra-ui|bootstrap|react-bootstrap|@mantine|@radix-ui|shadcn|tailwindcss|element-plus|vuetify|primeng|primevue|@angular/material)' package.json

# CSS approach
ls tailwind.config.* postcss.config.* 2>/dev/null         # Tailwind
find . -name "*.module.css" -o -name "*.module.scss" 2>/dev/null | head   # CSS Modules
grep -rl "styled-components\|@emotion" src 2>/dev/null | head             # CSS-in-JS
```

Ghi: tên lib + version, là design system trọn gói (MUI/Ant) hay utility (Tailwind)
hay custom; file theme/config ở đâu.

## 2. Design token

Tìm nơi định nghĩa token (màu, font, spacing, radius, shadow, breakpoint):
- Tailwind: `tailwind.config.js/ts` → mục `theme.extend`.
- MUI/Chakra/Mantine: file `theme`/`createTheme(...)`.
- CSS variables: grep `--[a-z-]+:` trong file global css/scss (`:root`).
- SCSS: file `_variables.scss`, `$color-*`, `$spacing-*`.
- Có Storybook/design-tokens package thì ưu tiên đọc.

Liệt kê token chính (palette màu, scale typography, scale spacing). Nếu token rải
rác/hardcode nhiều (màu hex lặp khắp nơi) → ghi là rủi ro nhất quán.

## 3. Component tái dùng

```bash
# Thư mục component dùng chung thường gặp
find src -type d \( -iname components -o -iname ui -o -iname common -o -iname shared -o -iname widgets \) 2>/dev/null

# Đếm mức độ tái dùng để tìm component "lõi" (import nhiều nhất)
# Với mỗi component nghi là dùng chung, đếm số file import:
grep -rl "from .*components/Button" src | wc -l
```

Lập bảng: tên component | đường dẫn | props/biến thể chính | mức dùng (cao/TB/thấp).
Tập trung vào component "lõi": Button, Input/Field, Select, Modal/Dialog, Table/
DataGrid, Card, Form, Layout/Page wrapper, Pagination, Toast/Notification, Tabs.
Ghi component nào là wrapper của lib nền (vd `<AppButton>` bọc `<MuiButton>`) —
màn mới phải dùng wrapper nội bộ chứ không gọi thẳng lib.

## 4. Mẫu màn hình (page archetype) — quan trọng cho "màn hình mẫu"

Duyệt thư mục pages/views/routes, phân loại màn hiện có theo dạng:
- **List/Table**: danh sách + filter + phân trang + actions.
- **Form**: tạo/sửa, validation, submit.
- **Detail**: xem chi tiết một bản ghi.
- **Dashboard**: nhiều widget/biểu đồ.
- **Wizard/Multi-step**, **Master-detail**, **Auth** (login/register).

Mỗi dạng chọn 1-2 màn ĐẠI DIỆN làm ứng viên màn hình mẫu, ghi: route + file +
component nó lắp ráp từ đâu. Đây chính là thư viện "mẫu" mà gap-analysis sẽ gán
cho ticket UI mới khi không có Figma.

## 5. Quy ước hiện hành (màn mới phải theo cho đồng bộ)

- **State**: Redux/Zustand/Pinia/Context/hook nội bộ — đặt store ở đâu, pattern nào.
- **Data fetching**: gọi API qua đâu (axios instance, react-query/SWR, service layer);
  loading/error/empty xử lý theo pattern chung nào (skeleton? spinner? empty state
  component?). Tìm 1 màn list làm mẫu xem cách chuẩn.
- **Routing**: khai báo route ở đâu, lazy-load không, guard quyền thế nào (nối với
  audit 02 §4 cơ chế đăng ký màn hình).
- **Form**: thư viện form (react-hook-form/formik/...), cách validate, hiển thị lỗi.
- **i18n**: có đa ngôn ngữ không, key đặt ở đâu, hardcode chữ có bị cấm không.
- **Responsive**: mobile-first? breakpoint nào? container/grid pattern.

## 6. Tính nhất quán (cảnh báo UI chắp vá)

Ghi nhận: component trùng chức năng (2 cái Modal khác nhau), style inline/hardcode
màu rải rác, nhiều cách làm cùng một việc (3 kiểu gọi API), thư mục component
hỗn loạn. Đây là cảnh báo cho TL: khi giao ticket UI mới, chỉ định rõ pattern/
component "đúng" để tránh dev nhân bản thêm biến thể.

## Lưu ý sampling
Repo FE lớn: không liệt kê hết mọi component. Ưu tiên component lõi (mục 3) +
mỗi archetype 1-2 màn đại diện (mục 4) là đủ cho mục đích gán màn hình mẫu.
Ghi rõ đã quét tới đâu.
