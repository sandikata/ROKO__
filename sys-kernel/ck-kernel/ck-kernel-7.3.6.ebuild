# Copyright 2026 Rosen Aleksandrov
# Distributed under the terms of the GNU General Public License v2

EAPI=8

KERNEL_IUSE_GENERIC_UKI=1

inherit kernel-build toolchain-funcs

# CK дървото излиза само за базовата версия (v7.3-ck1), затова:
#   PV=7.3.4  ->  CK дърво v7.3-ck1 + kernel.org patch-7.3.1.xz (7.3 -> 7.3.4)
# При ново ck издание (ck2) вдигни само CK_REV.
CK_REV=1
CK_BASE=$(ver_cut 1-2)
CK_TAG=v${CK_BASE}-ck${CK_REV}
PATCH_PV=${PV%_p*}

#PATCHSET=linux-gentoo-patches-${PATCH_PV}
PATCHSET=linux-gentoo-patches-7.3.1
#CONFIG_VER=${PATCH_PV}-gentoo
CONFIG_VER=7.3.1-gentoo
GENTOO_CONFIG_P=gentoo-kernel-config-g19

DESCRIPTION="Linux kernel (Con Kolivas CK tree) built with Gentoo patches"
HOMEPAGE="
	https://github.com/ckolivas/linux
	https://wiki.gentoo.org/wiki/Project:Distribution_Kernel
	https://www.kernel.org/
"
SRC_URI+="
	https://github.com/ckolivas/linux/archive/refs/tags/${CK_TAG}.tar.gz
		-> linux-ck-${CK_BASE}-ck${CK_REV}.tar.gz
	https://distfiles.gentoo.org/pub/proj/dist-kernel/patchsets/$(ver_cut 1-2)/${PATCHSET}.tar.xz
	https://gitweb.gentoo.org/proj/dist-kernel/gentoo-kernel-config.git/snapshot/${GENTOO_CONFIG_P}.tar.bz2
	https://distfiles.gentoo.org/pub/proj/dist-kernel/config/fedora-kernel-config-${CONFIG_VER}.tar.xz
"
# stable patch само за x.y.z (за чисто x.y няма patch-x.y.xz)
if [[ -n $(ver_cut 3 ${PATCH_PV}) ]]; then
	SRC_URI+="
		https://cdn.kernel.org/pub/linux/kernel/v$(ver_cut 1).x/patch-${PATCH_PV}.xz
	"
fi
# GitHub архивът се разархивира в linux-<tag без водещото v>
S=${WORKDIR}/linux-${CK_BASE}-ck${CK_REV}

LICENSE="GPL-2"
SLOT="${PV}"
KEYWORDS="~amd64"
IUSE="debug hardened"
RESTRICT="mirror"

BDEPEND="
	debug? ( dev-util/pahole )
"
PDEPEND="
	>=virtual/dist-kernel-${PV}
"

QA_FLAGS_IGNORED="
	usr/src/linux-.*/scripts/gcc-plugins/.*.so
	usr/src/linux-.*/vmlinux
"

src_prepare() {
	local patch

	if [[ -f ${WORKDIR}/patch-${PATCH_PV} ]]; then
		# Restore upstream SWIM timeout calls to avoid conflicts
		# with the Linux 7.3.6 stable patch.
		sed -i \
			-e 's/schedule_min_hrtimeout();/schedule_timeout(1);/g' \
			drivers/block/swim.c || die

		eapply "${WORKDIR}/patch-${PATCH_PV}"
	fi

	eapply "${WORKDIR}/${PATCHSET}"
	default

	# добавя _pN суфикса (ако има) след "-ck1" от Makefile-а;
	# без суфикс EXTRAVERSION не се пипа
	local extraversion=${PV#${PATCH_PV}}
	if [[ -n ${extraversion} ]]; then
		sed -i -e "s:^\(EXTRAVERSION =.*\):\1${extraversion/_/-}:" Makefile || die
	fi

	# "-ck1" идва от самото CK дърво, затова тук е само "-dist"
	local myversion="-dist"
	use hardened && myversion+="-hardened"
	echo "CONFIG_LOCALVERSION=\"${myversion}\"" > "${T}"/version.config || die

	local dist_conf_path="${WORKDIR}/${GENTOO_CONFIG_P}"

	local merge_configs=(
		"${T}"/version.config
		"${dist_conf_path}"/base.config
		"${dist_conf_path}"/6.12+.config
	)
	use debug || merge_configs+=(
		"${dist_conf_path}"/no-debug.config
	)
	if use hardened; then
		merge_configs+=( "${dist_conf_path}"/hardened-base.config )

		tc-is-gcc && merge_configs+=( "${dist_conf_path}"/hardened-gcc-plugins.config )

		if [[ -f "${dist_conf_path}/hardened-${ARCH}.config" ]]; then
			merge_configs+=( "${dist_conf_path}/hardened-${ARCH}.config" )
		fi
	fi

	use secureboot && merge_configs+=(
		"${dist_conf_path}/secureboot.config"
		"${dist_conf_path}/zboot.config"
	)

	# само amd64; за други архитектури върни case блока от gentoo-kernel
	[[ ${ARCH} == amd64 ]] || die "Unsupported arch ${ARCH}"
	cp "${WORKDIR}/fedora-kernel-config-${CONFIG_VER}/kernel-x86_64-fedora.config" .config || die

	kernel-build_merge_configs "${merge_configs[@]}"

	        ./scripts/config \
                -e SCHED_MUQSS \
                -e SMT_NICE \
                -e MUQSS_IOTIME \
                -e RQ_MC_LLC \
                -d RQ_NONE \
                -d RQ_SMT \
                -d RQ_MC \
                -d RQ_SMP \
                -d RQ_ALL \
                -e HZ_100 \
                -d HZ_250 \
                -d HZ_300 \
                -d HZ_1000 \
                -e HIGH_RES_TIMERS \
                -d RCU_NOCB_CPU \
                -d VIRT_CPU_ACCOUNTING_GEN \
                -e VIRT_CPU_ACCOUNTING_NATIVE \
                -d NO_HZ_FULL \
                -e NO_HZ_IDLE \
                -d CPU_FREQ_DEFAULT_GOV_SCHEDUTIL \
                -e CPU_FREQ_DEFAULT_GOV_PERFORMANCE \
                -d CPU_IDLE \
                -e X86_NATIVE_CPU || die
}
