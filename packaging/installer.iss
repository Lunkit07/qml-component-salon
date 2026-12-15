; ============================================================================
; qml-component-salon Inno Setup 6 安装包构建脚本（UTF-8 with BOM）
; 版本号由 .vscode/scripts/package.ps1 从 src/version.h 自动传入，确保全局版本一致
; ============================================================================

#ifndef MyAppVersion
  #define MyAppVersion "1.0.0"
#endif
#ifndef MyAppFileVersion
  #define MyAppFileVersion "1.0.0.0"
#endif
#ifndef SourceBinDir
  #define SourceBinDir "..\install\ninja-release\bin"
#endif
#ifndef OutputDistDir
  #define OutputDistDir "..\dist"
#endif

#define MyAppName "qml-component-salon"
#define MyAppDisplayName "qml-component-salon 控件交互沙龙"
#define MyAppPublisher "Lunkit"
#define MyAppURL "https://github.com/Lunkit07/qml-component-salon"
#define MyAppExeName "qml-component-salon.exe"

[Setup]
; 固定 AppId，保证后续新版本可平滑覆盖升级、无需先卸载
AppId={{8E4C7B2D-5F19-4A3E-9B61-2C8D0F7A1E53}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppVerName={#MyAppDisplayName} v{#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
AppUpdatesURL={#MyAppURL}/releases

; 安装包 EXE 右键「属性 -> 详细信息」版本元数据，与主程序 version.rc 完全一致
VersionInfoVersion={#MyAppFileVersion}
VersionInfoTextVersion={#MyAppVersion}
VersionInfoProductName={#MyAppName}
VersionInfoProductVersion={#MyAppFileVersion}
VersionInfoProductTextVersion={#MyAppVersion}
VersionInfoCompany={#MyAppPublisher}
VersionInfoDescription={#MyAppDisplayName} 安装程序 (v{#MyAppVersion})
VersionInfoCopyright=Copyright (C) 2026 {#MyAppPublisher}. All rights reserved.

; 默认按当前用户安装到 %LOCALAPPDATA%\Programs\qml-component-salon，无需管理员权限（也允许在弹窗切换）
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppDisplayName}
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

; 输出至 dist/qml-component-salon-Setup-<version>.exe
OutputDir={#OutputDistDir}
OutputBaseFilename={#MyAppName}-Setup-{#MyAppVersion}
SetupIconFile=..\src\app.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
UninstallDisplayName={#MyAppDisplayName}

; LZMA2 极限固实压缩，大幅缩减 Qt DLL 与软件渲染库体积
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no

[Messages]
SetupAppTitle=安装 - %1
SetupWindowTitle=安装 - %1
ButtonNext=下一步(&N) >
ButtonBack=< 上一步(&B)
ButtonInstall=安装(&I)
ButtonCancel=取消
ButtonFinish=完成(&F)
ButtonBrowse=浏览(&R)...
WelcomeLabel1=欢迎使用 [name] 安装向导
WelcomeLabel2=本向导将在您的电脑上安装 [name/ver]。%n%n安装程序自带完整的 Qt 6 与 VC++ 运行时，按当前用户安装，无需管理员权限。
ClickNext=点击“下一步”继续，或点击“取消”退出安装程序。
SelectDirDesc=您想将 [name] 安装到何处？
SelectDirLabel3=安装程序将把 [name] 安装到以下文件夹中。
SelectDirBrowseLabel=若要继续，请点击“下一步”。若要选择其他文件夹，请点击“浏览”。
DiskSpaceMBLabel=至少需要 [mb] MB 的可用磁盘空间。
SelectTasksDesc=您希望执行哪些附加任务？
SelectTasksLabel2=请选择安装 [name] 时要执行的附加任务，然后点击“下一步”。
ReadyLabel1=安装程序已准备好在您的电脑上安装 [name]。
ReadyLabel2a=点击“安装”继续安装，或点击“上一步”检查或更改设置。
InstallingLabel=正在安装 [name]，请稍候...
FinishedHeadingLabel=[name] 安装向导已完成
FinishedLabelNoIcons=安装程序已在您的电脑上完成 [name] 的安装。
FinishedLabel=安装程序已在您的电脑上完成 [name] 的安装。您可以通过已创建的快捷方式启动应用程序。
ClickFinish=点击“完成”退出安装程序。

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式(&D)"; GroupDescription: "附加快捷方式:"; Flags: unchecked

[Files]
; 部署完整运行时与第三方许可证，排除本地开发日志、调试符号及便携标记文件
Source: "{#SourceBinDir}\*"; DestDir: "{app}"; Excludes: "logs,logs\*,*.pdb,portable.flag"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppDisplayName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppDisplayName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "立即运行 {#MyAppDisplayName}"; Flags: nowait postinstall skipifsilent