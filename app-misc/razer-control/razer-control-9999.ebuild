# Copyright 2027 Razer Control contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..14} )

inherit meson python-single-r1 xdg git-r3

DESCRIPTION="Native GTK4/libadwaita control panel for OpenRazer devices"
HOMEPAGE="https://gitlab.com/RosenAleksandrov/razer-control"
EGIT_REPO_URI="https://gitlab.com/RosenAleksandrov/razer-control.git"
EGIT_BRANCH="feature/custom-lighting"

LICENSE="GPL-3+"
SLOT="0"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"

RDEPEND="
	${PYTHON_DEPS}
	>=gui-libs/gtk-4.10:4[introspection]
	>=gui-libs/libadwaita-1.4:1[introspection]
	x11-libs/gdk-pixbuf:2[introspection]
	$(python_gen_cond_dep '
		dev-python/pygobject:3[${PYTHON_USEDEP}]
		>=sys-apps/openrazer-3.12.5[client,daemon,${PYTHON_USEDEP}]
	')
"
BDEPEND="
	${PYTHON_DEPS}
	dev-libs/glib:2
	sys-devel/gettext
"

DOCS=( README.md CHANGELOG.md NIXOS.md VALIDATION.md docs )

src_configure() {
	local emesonargs=(
		-Dpython="${PYTHON}"
	)
	meson_src_configure
}
