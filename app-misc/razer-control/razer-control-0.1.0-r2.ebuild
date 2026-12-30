# Copyright 2026 Razer Control contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..14} )

inherit meson python-single-r1 xdg

DESCRIPTION="Native GTK4/libadwaita control panel for OpenRazer devices"
HOMEPAGE="https://gitlab.com/RosenAleksandrov/razer-control"
SRC_URI="https://gitlab.com/RosenAleksandrov/razer-control/-/archive/v${PV}/${PN}-v${PV}.tar.bz2 -> ${P}.tar.bz2"

S="${WORKDIR}/${PN}-v${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="
	${PYTHON_DEPS}
	>=gui-libs/gtk-4.10:4[introspection]
	>=gui-libs/libadwaita-1.4:1[introspection]
	$(python_gen_cond_dep '
		dev-python/pygobject:3[${PYTHON_USEDEP}]
		>=sys-apps/openrazer-3.12.5[client,daemon,${PYTHON_USEDEP}]
	')
"

BDEPEND="${PYTHON_DEPS} sys-devel/gettext dev-libs/glib:2"

DOCS=( README.md docs/HARDWARE-TESTS.md docs/API.md )
PATCHES=(
    "${FILESDIR}/${PN}-0.1.0-about.patch"
    "${FILESDIR}/${PN}-0.1.0-preview-core.patch"
    "${FILESDIR}/${PN}-0.1.0-preview-ui.patch"
    "${FILESDIR}/${PN}-0.1.0-lighting-art.patch"
    "${FILESDIR}/${PN}-0.1.0-lighting-ui.patch"
)

src_configure() {
	local emesonargs=(
		-Dpython="${PYTHON}"
	)
	meson_src_configure
}
