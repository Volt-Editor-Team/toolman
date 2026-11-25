module main

import maple

fn main() {
	println('Hello World!')
	data := maple.load_file("./example.maple") or {
		eprintln('Failed to load file example.maple (error: ${err})')
		exit(1)
	}
	println(data)
}
