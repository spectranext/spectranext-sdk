; process
; Direct XFS transfer wrappers for F_spectranext_op.
; Separate archive objects keep unrelated services out of 4 KiB ROM modules.
	include "spectranet.asm"

CMD_XFS_READ equ 8

PUBLIC spectranext_xfs_read

; int32_t spectranext_xfs_read(const spectranext_xfs_read_request_t *request);
; __FASTCALL__: HL points to the packed 139-byte request. ROM returns the
; actual byte count in DEHL, which is also z88dk's 32-bit return convention.
spectranext_xfs_read:
	push	ix
	ld		a, CMD_XFS_READ
	IXCALL	SPECTRANEXT
	pop	ix
	jr	c, spectranext_xfs_read_fail
	ret
spectranext_xfs_read_fail:
	ld	de, -1
	ld		hl, -1
	ret
