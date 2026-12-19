
# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=hatchling
PYTHON_COMPAT=( python3_{12..14} )

inherit distutils-r1 xdg

MY_PV="${PV%.*}-${PV##*.}"
MY_P="${PN}-${MY_PV}"

DESCRIPTION="GTK4 terminal emulator with integrated SSH and SFTP session management"
HOMEPAGE="https://github.com/big-comm/ashyterm"
SRC_URI="https://github.com/big-comm/ashyterm/archive/refs/tags/${MY_PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/${MY_P}"

LICENSE="MIT GPL-3"
SLOT="0"
KEYWORDS="~amd64"
IUSE=""

RDEPEND="
	app-crypt/libsecret[introspection]
	gui-libs/gtk:4[introspection]
	gui-libs/libadwaita[introspection]
	gui-libs/vte:2.91-gtk4[introspection]
	media-libs/gsound[introspection]
	net-misc/openssh
	net-misc/sshpass
	net-misc/rsync
	dev-python/pygobject[${PYTHON_USEDEP}]
	dev-python/pycairo[${PYTHON_USEDEP}]
	dev-python/setproctitle[${PYTHON_USEDEP}]
	dev-python/requests[${PYTHON_USEDEP}]
	dev-python/psutil[${PYTHON_USEDEP}]
	dev-python/regex[${PYTHON_USEDEP}]
	dev-python/pygments[${PYTHON_USEDEP}]
	dev-python/asyncssh[${PYTHON_USEDEP}]
"

PATCHES=(
    "${FILESDIR}/${P}-fix-initial-pty-queries.patch"
)

src_prepare() {
	# Encrypted backup support is optional at runtime.
	# py7zr is currently unavailable in Gentoo.
	sed -i '/^[[:space:]]*"py7zr",$/d' pyproject.toml || die

	distutils-r1_src_prepare
}
