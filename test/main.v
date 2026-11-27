module main

import toolman.tool_detector
// import maple2

fn main() {
	// println('Hello World!')
	// data := maple2.load_file("./example.maple", true) or {
	// 	eprintln('Failed to load file example.maple (error: ${err})')
	// 	exit(1)
	// }
	// println(data)
	languages := tool_detector.get_languages()
	println(languages)
}
