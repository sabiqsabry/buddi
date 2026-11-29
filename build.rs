//! Puts the icon, version details and manifest into the Windows program.

fn main() {
    for input in ["assets/windows/buddi.ico", "packaging/windows/app.manifest"] {
        println!("cargo::rerun-if-changed={input}");
    }
    // Windows programs are only ever built on Windows, where the resource compiler is.
    #[cfg(windows)]
    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() == Ok("windows") {
        winresource::WindowsResource::new()
            .set_icon_with_id("assets/windows/buddi.ico", "1")
            .set_manifest_file("packaging/windows/app.manifest")
            .set("ProductName", "buddi")
            .set("FileDescription", "buddi")
            .set("OriginalFilename", "buddi.exe")
            .set("LegalCopyright", "\u{a9} 2026 novusian. All rights reserved.")
            .compile()
            .expect("the Windows resources compile");
    }
}
