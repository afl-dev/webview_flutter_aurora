%global __provides_exclude_from ^%{_datadir}/%{name}/lib/.*$
%global __requires_exclude %{_flutter_excludes}

Name: ru.auroraos.webview_flutter_aurora_example
Summary: Demonstrates how to use the webview_flutter_aurora plugin.
Version: 0.1.0
Release: 1
License: Proprietary
Source0: %{name}-%{version}.tar.zst

BuildRequires: cmake
BuildRequires: ninja
BuildRequires: patchelf
BuildRequires: pkgconfig(Qt5Core)
BuildRequires: pkgconfig(Qt5Gui)
BuildRequires: pkgconfig(auroraapp)
BuildRequires: pkgconfig(qca2-qt5)

%global webview_launcher %{_libexecdir}/%{name}/ru.auroraos.webview-subprocess-launcher

%description
%{summary}.

%prep
%autosetup

%build
%cmake -GNinja \
       -DCMAKE_BUILD_TYPE=%{_flutter_build_type} \
       -DPSDK_VERSION=%{_flutter_psdk_version} \
       -DPSDK_MAJOR=%{_flutter_psdk_major} \
       -DWEBVIEW_SUBPROCESS_LAUNCHER_INSTALL_PATH=%{webview_launcher}
%ninja_build

%install
%ninja_install
mkdir -p %{buildroot}/%{_libexecdir}/%{name} && \
  mv %{buildroot}%{_libexecdir}/ru.auroraos.webview-subprocess-launcher %{buildroot}/%{webview_launcher} && \
  chmod +x %{buildroot}/%{webview_launcher} && \
  patchelf --set-rpath %{_datadir}/%{name}/lib %{buildroot}/%{webview_launcher}

%files
%{_bindir}/%{name}
%{webview_launcher}
%{_datadir}/%{name}/*
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
