module main

// import toolman.tool_detector
// import maple2
import os

// fn read_output(mut process os.Process) {
// 	for {
// 		stdout := process.stdout_read()
// 		if stdout.len > 0 {
// 			print(stdout)
// 		}

// 		stderr := process.stderr_read()
// 		if stderr.len > 0 {
// 			eprint(stderr)
// 		}

// 		if stdout.len == 0 && stderr.len == 0 {
// 			break
// 		}


// 	}
// }

fn main() {
	// println('Hello World!')
	// data := maple2.load_file("./example.maple", true) or {
	// 	eprintln('Failed to load file example.maple (error: ${err})')
	// 	exit(1)
	// }
	// println(data)
	// languages := tool_detector.get_languages()
	// println(languages)
	mut c := os.start_new_command('brew install lua') or {
	    panic(err)
	}

	for {
	    line := c.read_line()

	    if line.len > 0 {
	        println(line)
	    }

	    if c.eof {
	        break
	    }
	}

	println('Exit code: ${c.exit_code}')
}
