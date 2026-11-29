//! buddi: the productivity panel on its own. Everything it does lives in the shared
//! `blankr-panel` library, which also runs inside blankr.; this program only says which
//! product it is.

#![cfg_attr(windows, windows_subsystem = "windows")]

fn main() {
    blankr_panel::run(&blankr_panel::BUDDI);
}
