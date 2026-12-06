#ifndef SPDOS_H
#define SPDOS_H

#include <fcntl.h>
#include <sys/types.h>

/* libspdos forwards flags verbatim to Spectranet VFS, whose ABI differs
 * from z88dk's default fcntl.h (notably O_WRONLY and O_CREAT).
 * Keep these definitions aligned with spectranet-firmware/include/fcntl.inc. */
#undef O_RDONLY
#undef O_WRONLY
#undef O_RDWR
#undef O_ACCMODE
#undef O_APPEND
#undef O_CREAT
#undef O_TRUNC
#undef O_EXCL
#define O_RDONLY  0x0001
#define O_WRONLY  0x0002
#define O_RDWR    0x0003
#define O_ACCMODE 0x0003
#define O_APPEND  0x0008
#define O_CREAT   0x0100
#define O_TRUNC   0x0200
#define O_EXCL    0x0400

/* DOS-compatible filesystem functions forwarding to Spectranet VFS */

/* Undefine system macros that conflict with our function declarations */
#ifdef mkdir
#undef mkdir
#endif
#ifdef rmdir
#undef rmdir
#endif
#ifdef chmod
#undef chmod
#endif

#define SPDOS_CHMOD_COMMIT_FLASH 0x8000

/* File operations */
int __LIB__ open(const char *name, int flags, mode_t mode);
int __LIB__ close(int handle);
ssize_t __LIB__ read(int handle, void *buf, size_t len);
ssize_t __LIB__ write(int handle, void *buf, size_t len);
int __LIB__ readbyte(int fd);
int __LIB__ writebyte(int handle, int c);
long __LIB__ lseek(int fd, long posn, int whence);

/* Directory operations */
int __LIB__ mkdir(char *name);
int __LIB__ rmdir(char *name);
int __LIB__ chdir(char *name);
char __LIB__ *getcwd(char *buf, size_t buflen);

/* File management */
int __LIB__ rename(const char *s, const char *d);
int __LIB__ remove(char *name);
int __LIB__ unlink(char *name);
int __LIB__ chmod(const char *path, mode_t mode);
int __LIB__ fscommit(const char *path);

/* Directory reading */
int __LIB__ opendir(char *name);
int __LIB__ readdir(int dirhandle, void *buf);
int __LIB__ closedir(int dirhandle);

/* File status */
/* File mode constants (Spectranet VFS) */
#ifndef S_IFDIR
#define S_IFDIR 0x4000
#endif
#ifndef S_IFREG
#define S_IFREG 0x8000
#endif

/* Mount operations (Spectranet-specific) */
/**
 * Mount a filesystem at the specified mount point.
 * Note: if the mount point is already in use, the mount will fail.
 * To use a different mount point, you must first unmount the filesystem
 * using umount().
 * 
 * @param mount_point Mount point number (0-3)
 * @param password Password string. For HTTPS, the ready-to-send credential (1-255 printable ASCII bytes).
 * @param user_id User ID string. For HTTPS, the Authorization scheme (e.g. "Bearer"). Pass both fields as NULL for anonymous access.
 * @param path Mount source path (e.g., "/home/tnfs", "/test/https", or "" for XFS RAM)
 * @param hostname Hostname or server address (e.g., "remote.domain" or "ram" for XFS RAM)
 * @param protocol Protocol name (e.g., "tnfs", "xfs", "https")
 * 
 * @return 0 on success, -1 on error
 * 
 * @example
 * // Mount TNFS filesystem
 * mount(0, NULL, NULL, "/home/tnfs", "remote.domain", "tnfs");
 * 
 * // Mount XFS RAM filesystem
 * mount(0, NULL, NULL, "", "ram", "xfs");
 * 
 * // Mount with authentication
 * mount(0, "mypassword", "myuser", "/home/tnfs", "remote.domain", "tnfs");
 */
int __LIB__ mount(int mount_point, char* password, char* user_id, char* path, char* hostname, char *protocol);
int __LIB__ umount(int mount_point);

/* File status */
int __LIB__ stat(const char *path, struct stat *buf);
/* Check if a path is a directory */
int __LIB__ isdir(const char *path);

int __LIB__ setmountpoint(int mount_point);
int __LIB__ getmountpoint(void);

/* Filesystem capacity in KiB (1024 bytes), or -1L if unavailable/error.
 * Uses VFS SIZE/FREE for the explicit mount (0..3), without changing the
 * default mount. Zero means known zero, not unknown. Overlay capacity refers
 * to the writable layer. FuseX reports at most 2 GiB (2097152 KiB).
 */
long __LIB__ fssize(int mount_point);
long __LIB__ fsfree(int mount_point);

#endif /* SPDOS_H */
