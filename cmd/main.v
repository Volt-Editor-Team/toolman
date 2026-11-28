module main

import cli
import v.vmod
import os
import toolman.tool_detector
import strings

// TODO: add language flag for checking single langauge

const bold = '\x1b[1m'
const bold_gray = '\x1b[1;90m'
const red = '\x1b[31m'
const green = '\x1b[32m'
const cyan = '\x1b[1;36m'
const magenta = '\x1b[1;35m'
const format_reset = '\x1b[0m'

fn formatted_string(base string, format string) string {
	return '${format}${base}${format_reset}'
}

fn list_all_supported_languages() {
	languages := tool_detector.get_languages()

	mut content := strings.new_builder(4096)
	mut longest_path := 0 // longest string in last column to get first row separator to stretch far enough

	for lang, config in languages {
		mut availability_str := 'NOT FOUND'
		mut is_available_color := red

		is_available := config.get('availability').to_bool()
		if is_available {
			availability_str = 'FOUND'
			is_available_color = green
		}

		mut path_str := 'x'
		mut path_color := magenta
		if 'path' in config.to_map() {
			path_str = config.get('path').to_str()
			path_color = cyan
		}

		if path_str.len > longest_path {
			longest_path = path_str.len
		}

		content_str := '${lang:-15} ${formatted_string('${availability_str:-12}', is_available_color)} ${formatted_string(path_str, path_color)}'
		content.writeln(content_str)
	}

	println('')
	println(formatted_string('Detected available programming languages:', bold_gray))
	println('')
	println('${'NAME':-15} ${'STATUS':-12} PATH')
	println('-'.repeat(29 + longest_path)) // 15 (name) + 1 (space) + 12 (status) + 1 (space)
	println(content.str())
	println('')
}

fn list_all_supported_package_managers() {

	packages := tool_detector.get_package_managers()
	mut content := strings.new_builder(4096)
	mut longest_path := 0 // longest string in last column to get first row separator to stretch far enough

	for package, config in packages {
		mut availability_str := 'NOT FOUND'
		mut is_available_color := red

		is_available := config.get('availability').to_bool()
		if is_available {
			availability_str = 'FOUND'
			is_available_color = green
		}

		mut path_str := 'x'
		mut path_color := magenta
		if 'path' in config.to_map() {
			path_str = config.get('path').to_str()
			path_color = cyan
		}

		if path_str.len > longest_path {
			longest_path = path_str.len
		}

		content_str := '${package:-15} ${formatted_string('${availability_str:-12}', is_available_color)} ${formatted_string(path_str, path_color)}'
		content.writeln(content_str)
	}

	println('')
	println(formatted_string('Detected ${@OS} support package managers:', bold_gray))
	println('')
	println('${bold}${'NAME':-15} ${'STATUS':-12} PATH${format_reset}')
	println('-'.repeat(29 + longest_path)) // 15 (name) + 1 (space) + 12 (status) + 1 (space)
	println(content.str())
	println('')
}

pub fn main() {
	// TODO: load languages

	args := os.args.map(if it.starts_with('--') { it.replace_once('-', '') } else { it })

	vm := vmod.decode(@VMOD_FILE) or { panic(err) }
	mut commands := cli.Command{
		name:        vm.name
		description: vm.description
		version:     vm.version
		flags:       [
			cli.Flag{
				flag:        .bool
				name:        'help'
				abbrev:      'h'
				description: 'Show help message'
				global:      false // can change for chaining help flag
				required:    false
			},
			cli.Flag{
				flag:        .bool
				name:        'version'
				abbrev:      'v'
				description: 'Show version'
				global:      false
				required:    false
			},
			cli.Flag{
				flag:        .bool
				name:        'list-languages'
				abbrev:      'ls-l'
				description: 'List supported programming languages'
				global:      false
				required:    false
			},
			cli.Flag{
				flag:        .bool
				name:        'list-package-managers'
				abbrev:      'ls-pm'
				description: 'List supported package managers (os dependent)'
				global:      false
				required:    false
			},
			cli.Flag{
				flag:        .string_array
				name:        'language'
				abbrev:      'l'
				description: 'Show single language status'
				global:      false
				required:    false
			},
		]
		commands:    [
			cli.Command{
				name:        'help'
				description: 'Show help message'
				execute:     fn (cmd cli.Command) ! {
					println(cmd.root().help_message())
				}
			},
			cli.Command{
				name:        'version'
				description: 'Show version'
				execute:     fn (cmd cli.Command) ! {
					println(cmd.root().version())
				}
			},
			cli.Command{
				name: 'list-languages'
				alias: 'ls-l'
				flags: []
				execute: fn (cmd cli.Command) ! {
					list_all_supported_languages()
				}
			}
			cli.Command{
				name: 'list-package-managers'
				alias: 'ls-pm'
				execute: fn (cmd cli.Command) ! {
					list_all_supported_package_managers()
				}
			}
		]
		execute: fn (cmd cli.Command) ! {
			flags := cmd.flags.get_all_found()
			if flags.len == 0 || flags.len > 1 {
				println(formatted_string("\nA flag must be specified\n", bold_gray))
				cmd.execute_help()
				return
			}

			match flags[0].name {
				'help' { cmd.execute_help() }
				'version' { cmd.version() }
			    'list-languages' { list_all_supported_languages() }
			    'language' {
					all_languages := tool_detector.get_languages()
					mut target_languages := cmd.flags.get_strings('language') or { [] }

					for l in target_languages {
						println('')
						if l in all_languages {
							language := all_languages.get(l)
							println(formatted_string('Detected supported programming language: ${l}', bold_gray))
							println('Name: ${language.get('name').to_str()}')
							println('Extensions: ${language.get('extensions').to_array()}')
							println('Aliases: ${language.get('aliases').to_array()}')
							println('Executable: ${if language.get('availability').to_bool() { language.get('path').to_str() } else { 'Unknown' }}')
						} else {
							println(formatted_string('Unable to detect ${l} in supported languages', red))
						}
					}
					println('')
				}
			    'list-package-managers' { list_all_supported_package_managers() }
			    else { return }
			}
		}
	}
	commands.setup()
	commands.parse(args)
}
