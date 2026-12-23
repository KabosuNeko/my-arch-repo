# Repo Arch của Kabosu

Repo pacman cá nhân, build bằng GitHub Actions và phát hành qua GitHub Release. Không cần server.

Gói được build cho `x86-64-v3` trên thư viện của CachyOS, nên dùng cho CachyOS với CPU hỗ trợ `x86-64-v3`. Kiểm tra CPU:

```bash
/lib/ld-linux-x86-64.so.2 --help | grep x86-64-v3
```

## Dùng repo

Thêm khóa ký gói (chỉ làm một lần):

```bash
curl -fLO https://raw.githubusercontent.com/KabosuNeko/my-arch-repo/main/kabosu.asc
sudo pacman-key --add kabosu.asc
sudo pacman-key --lsign-key 50B367F497B8EADF20A930094F1B9C2631E3479C
```

Thêm vào cuối `/etc/pacman.conf`:

```ini
[kabosu]
SigLevel = Required DatabaseOptional
Server = https://github.com/KabosuNeko/my-arch-repo/releases/download/repository
```

Rồi cài gói:

```bash
sudo pacman -Syu yay-bin
```

Mỗi gói được ký GPG, pacman từ chối gói bị sửa hoặc không có chữ ký. Khóa bí mật nằm trong GitHub Secrets của repo, nên chỉ thêm repo nếu bạn tin tài khoản GitHub này. Database không được ký.

## Thêm hoặc bỏ gói

Danh sách nằm trong [packages.txt](packages.txt), mỗi dòng một pkgbase.

- **Gói AUR:** ghi tên, push lên `main`. Workflow `Sync AUR Packages` mở một PR chứa PKGBUILD. Đọc diff rồi merge, gói sẽ được build.
- **Gói tự viết:** tạo thư mục có `PKGBUILD` và ghi `local:<tên thư mục>`.
- **Bỏ gói:** xóa dòng đó. PR kế tiếp xóa thư mục, lần build sau xóa file khỏi Release.

## Tự động hóa

| Workflow | Chạy khi | Việc |
| --- | --- | --- |
| `sync-aur.yml` | 03:07 UTC hằng ngày, hoặc khi `packages.txt` đổi | Lấy PKGBUILD mới từ CachyOS hoặc AUR, mở PR |
| `build-release.yml` | 04:15 UTC hằng ngày, hoặc khi PKGBUILD trên `main` đổi | Build gói có phiên bản mới, cập nhật Release |

Gói `-git` tự build lại khi upstream có commit mới, không qua PR. Gói build lỗi thì giữ bản cũ.

Cần bật trong Settings > Actions > General: **Allow GitHub Actions to create and approve pull requests**.

## Nguồn

Fork từ [nhktmdzhg/my-arch-repo](https://github.com/nhktmdzhg/my-arch-repo).
