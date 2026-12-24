# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cargo systemd

DESCRIPTION="Xbox PC gaming services for Linux and macOS"
HOMEPAGE="https://github.com/xodus-gaming/xodus"

# Xodus revision used by the legacy Forza runtime.
MY_COMMIT="7b236772297b3475ea4f3cb830feb5b224f3064a"
SRC_URI="https://github.com/xodus-gaming/xodus/archive/${MY_COMMIT}.tar.gz -> ${PN}-${MY_COMMIT}.tar.gz"
S="${WORKDIR}/${PN}-${MY_COMMIT}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS=""
# cargo_live_src_unpack fetches the Git dependencies pinned in Cargo.lock.
PROPERTIES="live"

RDEPEND="
	dev-libs/protobuf
	dev-libs/protobuf-c
"
DEPEND="${RDEPEND}"
BDEPEND="dev-vcs/git"

PATCHES=(
	"${FILESDIR}/xodus-msa-token-error-handling.patch"
)

src_unpack() {
	default
	cd "${S}" || die

	# OpenXbox hosts the xal commit pinned in Cargo.lock.
	local -x CARGO_NET_GIT_FETCH_WITH_CLI=true
	local -x GIT_TERMINAL_PROMPT=0
	local -x GIT_CONFIG_COUNT=1
	local -x GIT_CONFIG_KEY_0="url.https://github.com/OpenXbox/xal-rs.insteadOf"
	local -x GIT_CONFIG_VALUE_0="https://github.com/AllanVester/xal-rs"

	cargo_live_src_unpack
}

src_configure() {
	cargo_src_configure --frozen
}

src_install() {
	systemd_douserunit "${FILESDIR}/xodus.service"

	local crate
	for crate in "${S}"/crates/xodus-*; do
		cargo_src_install --path "${crate}"
	done
}
