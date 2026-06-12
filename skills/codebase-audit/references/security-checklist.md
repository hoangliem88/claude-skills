# Security Checklist — Pha 4

Đi qua từng nhóm dưới đây. Mỗi nhóm có: điều cần kiểm + pattern grep gợi ý.
Nguyên tắc: chỉ báo cáo finding có dẫn chứng; mô tả lỗ hổng và cách sửa,
KHÔNG viết payload/exploit chi tiết.

## A. Secrets & thông tin nhạy cảm trong repo

Kiểm: API key, password, private key, token hardcode trong code hoặc commit vào repo
(kể cả file `.env` thật bị commit thay vì chỉ `.env.example`).

```bash
# Ưu tiên gitleaks nếu cài được: gitleaks detect --no-git -v
grep -rniE "(api[_-]?key|secret|password|passwd|pwd|token|private[_-]?key)\s*[:=]\s*['\"][^'\"]{8,}" \
  --include="*.{js,ts,java,cs,py,go,php,rb,json,yml,yaml,xml,properties,env}" . \
  --exclude-dir={node_modules,vendor,dist,.git} | grep -viE "(example|sample|placeholder|your[_-]|xxx|changeme|process\.env|os\.environ|getenv|System\.getenv|Environment\.)"
grep -rl "BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY" . --exclude-dir=.git
ls -la | grep -E "^\..*env"   # .env thật có bị commit không (kiểm tra .gitignore)
git log --diff-filter=A --name-only | grep -iE "\.env$|secret|credential"  # lịch sử
```

Lưu ý: secret từng commit rồi xóa vẫn nằm trong git history → vẫn là Critical,
khuyến nghị rotate key + làm sạch history.

## B. Injection

- **SQL injection**: query nối chuỗi thay vì parameterized.
  Grep: `("SELECT|"INSERT|"UPDATE|"DELETE).*(\+|\$\{|%s|f")` , `\.raw\(`, `executeQuery\(.*\+`,
  `string.Format.*SELECT`, query trong template literal có `${`.
- **NoSQL injection**: truyền thẳng `req.body`/`req.query` vào `find()`/`$where`.
- **Command injection**: `exec|execSync|spawn|os.system|subprocess|Runtime.getRuntime|shell_exec|Process.Start`
  với input từ user.
- **Path traversal**: ghép path từ input (`path.join(.*req\.|open(.*request\.`)
  không sanitize `..`.
- **XSS** (nếu render HTML server-side hoặc có frontend):
  `dangerouslySetInnerHTML|v-html|innerHTML\s*=|\|\s*safe|Html.Raw|echo \$_`,
  template engine tắt escape.
- **SSRF**: fetch/request tới URL lấy từ input user không whitelist.
- **Deserialization**: `pickle.loads|ObjectInputStream|unserialize\(|BinaryFormatter` với data ngoài.

## C. Xác thực & phân quyền

- Endpoint thiếu auth: đối chiếu bảng endpoint Pha 2 — route nào không qua
  middleware auth? Có hợp lý không (public thật sự hay quên)?
- **IDOR / thiếu kiểm tra ownership**: handler lấy resource theo id từ request
  (`findById(req.params.id)`) mà không kiểm resource thuộc về user hiện tại.
  Đây là lỗi phổ biến nhất trong dự án outsource — kiểm kỹ.
- JWT: secret yếu/hardcode, `algorithms` không pin (chấp nhận `none`), không kiểm
  `exp`, token sống quá dài, refresh token không revoke được.
- Password: hash bằng gì (`md5|sha1` cho password = High; đúng chuẩn là
  bcrypt/argon2/scrypt/PBKDF2), có salt không, policy độ mạnh.
- Session: cookie thiếu `HttpOnly|Secure|SameSite`; session fixation.
- Phân quyền chỉ check ở frontend; admin route chỉ giấu URL.
- Rate limit cho login/OTP/forgot-password có không (brute force).

## D. Input validation & data exposure

- Validation tập trung (schema/DTO/annotation) hay rải rác/thiếu? Endpoint nhận
  body mà bind thẳng vào entity (mass assignment / over-posting)?
- Response trả thừa field nhạy cảm: trả nguyên entity có `password|hash|token|ssn`.
- File upload: kiểm type/size không, lưu ở đâu, tên file có sanitize, có thể
  upload file thực thi vào thư mục public không.
- PII trong log: grep `log.*\b(password|token|card|cvv|otp)\b`.
- CORS: `Access-Control-Allow-Origin: *` kèm credentials; whitelist origin từ config?

## E. Error handling & logging

- Stack trace / SQL error trả thẳng cho client ở production (lộ cấu trúc nội bộ).
- `DEBUG=true` / `app.debug` / `ASPNETCORE_ENVIRONMENT=Development` trong config prod.
- Catch rỗng nuốt lỗi (`catch {}`/`except: pass`) ở luồng quan trọng (thanh toán,
  ghi dữ liệu) → rủi ro mất nhất quán dữ liệu, xếp vào RISK.
- Có audit log cho hành động nhạy cảm (đổi quyền, xóa dữ liệu, giao dịch) không.

## F. Dependency & cấu hình

```bash
npm audit --omit=dev || npm audit          # Node
pip-audit || pip list --outdated           # Python
composer audit                             # PHP
dotnet list package --vulnerable           # .NET
mvn org.owasp:dependency-check-maven:check # Java (nặng, chỉ khi cần)
```
- Không có mạng/tool → ghi rõ "chưa scan CVE" + liệt kê dependency có version
  quá cũ/EOL nhận biết được (vd framework major version đã hết hỗ trợ).
- Lockfile có tồn tại và được commit không.
- Docker: image base quá cũ, chạy bằng root, COPY secrets vào image,
  port không cần thiết.
- HTTP thay vì HTTPS trong URL gọi nội bộ/external chứa credential.

## G. Rủi ro phi bảo mật (mục 4 của report)

- **Test**: đếm file test / file nguồn; module quan trọng (thanh toán, auth) có test không.
- **Bus factor**: file >500 LOC + phức tạp + không test + ít người commit
  (`git log --format='%an' -- <file> | sort -u | wc -l`).
- **Dependency EOL**: framework/runtime hết hỗ trợ (vd Node ≤16, .NET Core 3.x,
  Spring Boot 2.x, Python 3.8-, PHP 7.x, Django 3.x...). Đối chiếu hiểu biết về
  lifecycle; nếu không chắc, ghi "cần kiểm tra lifecycle" thay vì khẳng định.
- **SPOF**: 1 instance DB không backup script, queue không DLQ, không health check.
- **Thiếu CI/CD**, deploy thủ công; thiếu môi trường staging.
- **Migration**: schema thay đổi tay không qua migration (đối chiếu migration folder
  với model).

## Tiêu chí xếp mức độ (nhắc lại)

- **Critical**: khai thác trực tiếp hoặc lộ dữ liệu ngay — secrets trong repo,
  SQL injection xác nhận được, endpoint admin không auth, password plaintext/md5.
- **High**: lỗ hổng rõ ràng cần điều kiện — IDOR, JWT không kiểm exp, dependency
  có CVE đã biết mức high, debug mode prod.
- **Medium**: thực hành xấu tăng bề mặt tấn công — CORS *, thiếu rate limit,
  validation rải rác, lộ stack trace.
- **Low**: nên cải thiện — header bảo mật thiếu, log dư thừa, comment chứa
  thông tin nội bộ.

False positive thường gặp: biến tên `password` nhưng đọc từ env; query builder
trông giống nối chuỗi nhưng thực ra parameterized; secret trong file test/fixture
(vẫn nhắc nhưng hạ mức độ). Kiểm tra ngữ cảnh trước khi báo cáo.
