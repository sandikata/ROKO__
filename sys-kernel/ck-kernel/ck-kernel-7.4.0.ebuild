# Copyright 2026 Rosen Aleksandrov
# Distributed under the terms of the GNU General Public License v2

EAPI=8

KERNEL_IUSE_GENERIC_UKI=1

inherit kernel-build toolchain-funcs

CK_REV=2
CK_BASE=$(ver_cut 1-2)
CK_TAG=v${CK_BASE}-ck${CK_REV}

GENPATCHES_VER=1
GENPATCHES_P=genpatches-${CK_BASE}-${GENPATCHES_VER}

CONFIG_VER=7.3.1-gentoo
GENTOO_CONFIG_P=gentoo-kernel-config-g19

DESCRIPTION="Linux kernel (Con Kolivas CK tree) built with Gentoo patches"
HOMEPAGE="
	https://github.com/ckolivas/linux
	https://dev.gentoo.org/~mpagano/genpatches
	https://wiki.gentoo.org/wiki/Project:Distribution_Kernel
"

SRC_URI+="
	https://github.com/ckolivas/linux/archive/refs/tags/${CK_TAG}.tar.gz
		-> linux-ck-${CK_BASE}-ck${CK_REV}.tar.gz
	https://distfiles.gentoo.org/pub/proj/kernel/genpatches/${GENPATCHES_P}.base.tar.xz
	https://distfiles.gentoo.org/pub/proj/kernel/genpatches/${GENPATCHES_P}.extras.tar.xz
	https://gitweb.gentoo.org/proj/dist-kernel/gentoo-kernel-config.git/snapshot/${GENTOO_CONFIG_P}.tar.bz2
	https://distfiles.gentoo.org/pub/proj/dist-kernel/config/fedora-kernel-config-${CONFIG_VER}.tar.xz
"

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

src_unpack() {
	mkdir -p "${WORKDIR}/genpatches" || die

	local archive
	for archive in ${A}; do
		case ${archive} in
			${GENPATCHES_P}.*.tar.xz)
				cd "${WORKDIR}/genpatches" || die
				;;
			*)
				cd "${WORKDIR}" || die
				;;
		esac

		unpack "${archive}"
	done
}

src_prepare() {
	eapply "${WORKDIR}/genpatches"
	default

	local myversion="-dist"
	use hardened && myversion+="-hardened"

	echo "CONFIG_LOCALVERSION=\"${myversion}\"" \
		> "${T}/version.config" || die

	local dist_conf_path="${WORKDIR}/${GENTOO_CONFIG_P}"

	local merge_configs=(
		"${T}/version.config"
		"${dist_conf_path}/base.config"
		"${dist_conf_path}/6.12+.config"
	)

	use debug || merge_configs+=(
		"${dist_conf_path}/no-debug.config"
	)

	if use hardened; then
		merge_configs+=(
			"${dist_conf_path}/hardened-base.config"
		)

		tc-is-gcc && merge_configs+=(
			"${dist_conf_path}/hardened-gcc-plugins.config"
		)

		if [[ -f "${dist_conf_path}/hardened-${ARCH}.config" ]]; then
			merge_configs+=(
				"${dist_conf_path}/hardened-${ARCH}.config"
			)
		fi
	fi

	use secureboot && merge_configs+=(
		"${dist_conf_path}/secureboot.config"
		"${dist_conf_path}/zboot.config"
	)

	[[ ${ARCH} == amd64 ]] || die "Unsupported arch ${ARCH}"

	cp "${WORKDIR}/fedora-kernel-config-${CONFIG_VER}/kernel-x86_64-fedora.config" \
		.config || die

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
		-e PREEMPT_NODEF \
		-d SCHED_CLASS_EXT \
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
		-e X86_NATIVE_CPU \
		-d LOCALVERSION_AUTO || die
}
