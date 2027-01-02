# Copyright 2026 Rosen Aleksandrov
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{11..14} )

inherit gnome2-utils meson python-single-r1 xdg

DESCRIPTION="GTK4 hardware and system audio mixer for Sound Blaster Audigy"
HOMEPAGE="https://gitlab.com/RosenAleksandrov/audigy-control"
SRC_URI="https://gitlab.com/RosenAleksandrov/audigy-control/-/archive/v${PV}/${PN}-v${PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${PN}-v${PV}"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RESTRICT="!test? ( test )"

RDEPEND="
	${PYTHON_DEPS}
	$(python_gen_cond_dep '
		dev-python/pygobject[${PYTHON_USEDEP}]
	    dev-python/pycairo[${PYTHON_USEDEP}]
	')
	>=gui-libs/gtk-4.6:4[introspection]
	>=gui-libs/libadwaita-1.2:1[introspection]
	media-libs/alsa-lib
	>=media-libs/libpulse-16.0
	x11-themes/hicolor-icon-theme
"
DEPEND="test? ( ${RDEPEND} )"
BDEPEND="
	${PYTHON_DEPS}
	dev-util/glib-utils
	dev-util/gtk-update-icon-cache
	sys-devel/gettext
"

DOCS=( README.md CHANGELOG.md VALIDATION.md )

PATCHES=(
    "${FILESDIR}/${P}-tray-hotkeys.patch"
    "${FILESDIR}/${P}-pipewire-null-labels.patch"
    "${FILESDIR}/${P}-global-shortcut-editor.patch"
    "${FILESDIR}/${P}-pipewire-port-labels.patch"
    "${FILESDIR}/${P}-responsive-layout.patch"
	"${FILESDIR}/${P}-tone-presets.patch"
	"${FILESDIR}/${P}-hardware-peq.patch"
	"${FILESDIR}/${P}-stereo-waveform.patch"
	"${FILESDIR}/${P}-dynamic-dropdowns.patch"
	"${FILESDIR}/${P}-peq-band-layout.patch"
	"${FILESDIR}/${P}-peq-shelves-profiles.patch"
	"${FILESDIR}/${P}-peq-headroom-meter.patch"
	"${FILESDIR}/${P}-output-gain-profiles.patch"
	"${FILESDIR}/${P}-master-profiles-aligned-sliders.patch"
)

src_configure() {
	local emesonargs=(
		-Dpython_exec="${PYTHON}"
	)
	meson_src_configure
}

src_install() {
	meson_src_install
	python_optimize
	docinto kernel
	dodoc kernel/README.md
}

pkg_postinst() {
	gnome2_schemas_update
	xdg_pkg_postinst
	elog "Independent SB1550 output controls require the matching kernel patches."
	elog "The application does not modify the kernel."
}

pkg_postrm() {
	gnome2_schemas_update
	xdg_pkg_postrm
}
