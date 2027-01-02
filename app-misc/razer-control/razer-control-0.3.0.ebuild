# Copyright 2026-2027 Razer Control contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{12..14} )

inherit meson python-single-r1 xdg

DESCRIPTION="Native GTK4/libadwaita control panel for OpenRazer devices"
HOMEPAGE="https://gitlab.com/RosenAleksandrov/razer-control"
SRC_URI="https://gitlab.com/RosenAleksandrov/${PN}/-/archive/v${PV}/${PN}-v${PV}.tar.bz2 -> ${P}.tar.bz2"
S="${WORKDIR}/${PN}-v${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="amd64"
IUSE="test"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="mirror !test? ( test )"

RDEPEND="
	${PYTHON_DEPS}
	>=gui-libs/gtk-4.10:4[introspection]
	>=gui-libs/libadwaita-1.4:1[introspection]
	x11-libs/gdk-pixbuf:2[introspection]
	gnome-base/librsvg:2
	$(python_gen_cond_dep '
		dev-python/dbus-python[${PYTHON_USEDEP}]
		dev-python/pygobject:3[${PYTHON_USEDEP}]
		>=sys-apps/openrazer-3.12.5[client,daemon,${PYTHON_USEDEP}]
	')
"
BDEPEND="
	${PYTHON_DEPS}
	dev-libs/glib:2
	sys-devel/gettext
	test? (
		$(python_gen_cond_dep '
			dev-python/pygobject:3[${PYTHON_USEDEP}]
		')
		dev-util/desktop-file-utils
	)
"

DOCS=(
	README.md
	CHANGELOG.md
	NIXOS.md
	VALIDATION.md
	docs/API.md
	docs/HARDWARE-TESTS.md
	docs/KEYMAP.md
)

src_configure() {
	local emesonargs=(
		-Dpython="${PYTHON}"
	)

	meson_src_configure
}
