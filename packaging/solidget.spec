# Solidget as an RPM, built on Copr: https://copr.fedorainfracloud.org/coprs/livlign/solidget/
# The version must match package/metadata.json (tests/run.sh checks).

%global plugin_id io.github.solidget

Name:           solidget
Version:        0.11.0
Release:        1%{?dist}
Summary:        Live stats, PC specs and your day in one Plasma desktop widget

# Widget: GPL-2.0-or-later. Bundled fonts (Silkscreen, Manrope, JetBrains Mono): OFL-1.1.
License:        GPL-2.0-or-later AND OFL-1.1
URL:            https://github.com/livlign/solidget
Source0:        %{url}/archive/v%{version}/%{name}-%{version}.tar.gz

BuildArch:      noarch
BuildRequires:  python3

Requires:       plasma-workspace >= 6.0
Requires:       libplasma
Requires:       plasma5support
Requires:       kf6-kirigami
Requires:       kf6-ksvg
Requires:       libksysguard
Requires:       ksystemstats
Requires:       python3

%description
Solidget is a desktop widget for KDE Plasma 6: live CPU, GPU, memory,
network and disk stats, your PC's specs, a clock with weather, and more,
in one board that matches your Plasma desktop.

After installing, right-click the desktop, choose Add Widgets and search
for Solidget.

%prep
%autosetup -n %{name}-%{version}

%build
# Nothing to build: QML, JavaScript and one Python helper.

%install
install -d %{buildroot}%{_datadir}/plasma/plasmoids/%{plugin_id}
cp -a package/. %{buildroot}%{_datadir}/plasma/plasmoids/%{plugin_id}/
find %{buildroot}%{_datadir}/plasma/plasmoids/%{plugin_id} \
    \( -name __pycache__ -o -name '*.pyc' \) -prune -exec rm -rf {} +
# The helper runs as "python3 -I specs.py", so it needs no exec bit.
chmod 0644 %{buildroot}%{_datadir}/plasma/plasmoids/%{plugin_id}/contents/code/specs.py

%check
python3 -c 'import json, sys; v = json.load(open("package/metadata.json"))["KPlugin"]["Version"]; sys.exit(v != "%{version}")'

%files
%license LICENSE package/contents/fonts/OFL-*.txt
%doc README.md CHANGELOG.md
%{_datadir}/plasma/plasmoids/%{plugin_id}/

%changelog
* Tue Dec 01 2026 Solidget contributors - 0.11.0-1
- Settings redrawn as a quiet list; tiles chart along the bottom, with
  plain readouts and helpful empty states; see CHANGELOG.md for 0.11.0

* Thu Nov 12 2026 Solidget contributors - 0.10.7-1
- Now playing no longer goes blank when a browser leaves an empty player
  behind; see CHANGELOG.md for what's in 0.10.7

* Wed Nov 11 2026 Solidget contributors - 0.10.6-1
- The Bluetooth tile redrawn to match the board, with options in
  Settings; see CHANGELOG.md for what's in 0.10.6

* Fri Nov 06 2026 Solidget contributors - 0.10.5-1
- A calmer Soft Bento and a polish pass over every look; see CHANGELOG.md
  for what's in 0.10.5

* Fri Nov 06 2026 Solidget contributors - 0.10.4-1
- Now playing redrawn for Instrument Panel and tidier in every style; see
  CHANGELOG.md for what's in 0.10.4

* Fri Nov 06 2026 Solidget contributors - 0.10.3-1
- Clocks that match their board, readable text on colored cards, a calmer
  Temperatures tile and release notes in Settings; see CHANGELOG.md for
  what's in 0.10.3

* Tue Nov 03 2026 Solidget contributors - 0.10.2-1
- Detail chips that wrap onto two lines no longer push past the bottom of
  a tile; see CHANGELOG.md for what's in 0.10.2

* Tue Nov 03 2026 Solidget contributors - 0.10.1-1
- Long readout values (like GPU memory in Instrument Panel) are no longer
  cut off; see CHANGELOG.md for what's in 0.10.1

* Tue Nov 03 2026 Solidget contributors - 0.10.0-1
- Neon, Soft and Brutal styles, eight new color themes, Fine-tune for any
  style, colors and looks sorted light to dark; see CHANGELOG.md for what's
  in 0.10.0

* Tue Nov 03 2026 Solidget contributors - 0.9.0-1
- Every style redesigned tile by tile, new Instrument Panel and Soft Bento
  looks, a shorter Look tab with Surprise me, the audio output on Now
  playing and a daily update check; see CHANGELOG.md for what's in 0.9.0

* Wed Oct 21 2026 Solidget contributors - 0.8.1-1
- Crisp Snow and Midnight in Glass, lighter ring glow, two details on small
  gauge tiles; see CHANGELOG.md for what's in 0.8.1

* Tue Oct 20 2026 Solidget contributors - 0.8.0-1
- System health and Bluetooth tiles, Wi-Fi signal bars, 12/24-hour clock
  setting; see CHANGELOG.md for what's in 0.8.0

* Tue Oct 20 2026 Solidget contributors - 0.7.3-1
- Smoother temperature bars; see CHANGELOG.md for what's in 0.7.3

* Sat Oct 17 2026 Solidget contributors - 0.7.2-1
- A livelier desk pet: real fetch, new poses and routines, naps when tired,
  its own bed, treats; see CHANGELOG.md for what's in 0.7.2

* Sat Oct 17 2026 Solidget contributors - 0.7.1-1
- Fixes: the widget fits its screen, a calmer RGB theme, uncut pictures;
  see CHANGELOG.md for what's in 0.7.1

* Sat Oct 17 2026 Solidget contributors - 0.7.0-1
- New Uptime tile, a room and care for the desk pet, three new themes;
  see CHANGELOG.md for what's in 0.7.0

* Thu Oct 15 2026 Solidget contributors - 0.6.0-1
- First RPM release; see CHANGELOG.md for what's in 0.6.0
