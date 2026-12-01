fn main() {
    println!("cargo:rerun-if-changed=assets/app.ico");
    winres::WindowsResource::new()
        .set_icon("assets/app.ico")
        .compile()
        .expect("could not embed the Windows application icon");
}
