module main

import cli
import v.vmod
import os
import toolman.tool_detector
import strings
import time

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

fn list_all_supported_languages() ! {
	languages := tool_detector.get_languages()

	mut content := strings.new_builder(4096)
	mut longest_path := 0 // longest string in last column to get first row separator to stretch far enough

	for lang, config in languages {
		is_available := config.get('availability')!.to_bool()
		availability_str := if is_available { 'FOUND' } else { 'NOT FOUND' }
		is_available_color := if is_available { green } else { red }

		has_path := 'path' in config.to_map()
		path_str := if has_path { config.get('path')!.to_str() } else { 'x' }
		path_color := if has_path { cyan } else { magenta }

		if path_str.len > longest_path {
			longest_path = path_str.len
		}

		content_str := '${lang:-15} ${formatted_string('${availability_str:-13}', is_available_color)} ${formatted_string(path_str, path_color)}'
		content.writeln(content_str)
	}

	println(formatted_string('Detected available programming languages:', bold_gray))
	println('')
	println('${'NAME':-15} ${'STATUS':-13} PATH')
	println('-'.repeat(29 + longest_path)) // 15 (name) + 1 (space) + 12 (status) + 1 (space)
	println(content.str())
}

fn list_all_supported_package_managers() ! {
	packages := tool_detector.get_package_managers()
	mut content := strings.new_builder(4096)
	mut longest_path := 0 // longest string in last column to get first row separator to stretch far enough

	for package, config in packages {
		is_available := config.get('availability')!.to_bool()
		availability_str := if is_available { 'FOUND' } else { 'NOT FOUND' }
		is_available_color := if is_available { green } else { red }

		has_path := 'path' in config.to_map()
		path_str := if has_path { config.get('path')!.to_str() } else { 'x' }
		path_color := if has_path { cyan } else { magenta }

		if path_str.len > longest_path {
			longest_path = path_str.len
		}

		content_str := '${package:-30} ${formatted_string('${availability_str:-12}', is_available_color)} ${formatted_string(path_str, path_color)}'
		content.writeln(content_str)
	}

	println(formatted_string('Detected ${@OS} supported package managers:', bold_gray))
	println('')
	println('${bold}${'NAME':-30} ${'STATUS':-12} PATH${format_reset}')
	println('-'.repeat(44 + longest_path)) // 30 (name) + 1 (space) + 12 (status) + 1 (space)
	println(content.str())
}

fn list_all_supported_lsps() ! {
	packages := tool_detector.get_lsps()
	mut content := strings.new_builder(4096)
	mut longest_path := 0 // longest string in last column to get first row separator to stretch far enough

	for package, config in packages {
		is_available := config.get('availability')!.to_bool()
		availability_str := if is_available { 'FOUND' } else { 'NOT FOUND' }
		is_available_color := if is_available { green } else { red }

		has_path := 'path' in config.to_map()
		path_str := if has_path { config.get('path')!.to_str() } else { 'x' }
		path_color := if has_path { cyan } else { magenta }

		if path_str.len > longest_path {
			longest_path = path_str.len
		}

		content_str := '${package:-30} ${formatted_string('${availability_str:-12}', is_available_color)} ${formatted_string(path_str, path_color)}'
		content.writeln(content_str)
	}

	println(formatted_string('Detected supported lsps:', bold_gray))
	println('')
	println('${bold}${'NAME':-30} ${'STATUS':-12} PATH${format_reset}')
	println('-'.repeat(44 + longest_path)) // 30 (name) + 1 (space) + 12 (status) + 1 (space)
	println(content.str())
}

pub fn main() {
	stopwatch := time.new_stopwatch()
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
				flag:        .bool
				name:        'list-lsps'
				abbrev:      'ls-lsp'
				description: 'List supported lsps'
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
			cli.Flag{
				flag:        .string_array
				name:        'package-manager'
				abbrev:      'pm'
				description: 'Show single package manager status'
				global:      false
				required:    false
			},
			cli.Flag{
				flag:        .string_array
				name:        'lsp'
				description: 'Show single lsp status'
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
				name:    'list-languages'
				alias:   'ls-l'
				flags:   []
				execute: fn (cmd cli.Command) ! {
					list_all_supported_languages()!
				}
			},
			cli.Command{
				name:    'list-package-managers'
				alias:   'ls-pm'
				execute: fn (cmd cli.Command) ! {
					list_all_supported_package_managers()!
				}
			},
			cli.Command{
				name:    'list-lsps'
				alias:   'ls-lsp'
				execute: fn (cmd cli.Command) ! {
					list_all_supported_lsps()!
				}
			},
		]
		execute:     fn (cmd cli.Command) ! {
			flags := cmd.flags.get_all_found()
			if flags.len == 0 || flags.len > 1 {
				println(formatted_string('\nA flag must be specified\n', bold_gray))
				cmd.execute_help()
				return
			}

			match flags[0].name {
				'help' { cmd.execute_help() }
				'version' { cmd.version() }
				'list-languages' { list_all_supported_languages()! }
				'language' {
					mut target_languages := cmd.flags.get_strings('language') or { [] }

					for l in target_languages {
						if language := tool_detector.get_language(l) {
							println(formatted_string('Detected supported programming language: ${l}', bold_gray))
							println('Name: ${language.get('name')!.to_str()}')
							println('Extensions: ${language.get('extensions')!.to_array()}')
							println('Aliases: ${language.get('aliases')!.to_array()}')
							println('Executable: ${if language.get('availability')!.to_bool() {
								language.get('path')!.to_str()
							} else {
								'Unknown'
							}}')
						} else {
							println(formatted_string('Unable to detect ${l} in supported languages', red))
						}
					}
					println('')
				}
				'list-package-managers' { list_all_supported_package_managers()! }
				'package-manager' {
					mut target_pms := cmd.flags.get_strings('package-manager') or { [] }

					for package_manager in target_pms {
						if pm := tool_detector.get_package_manager(package_manager) {
							println(formatted_string('Detected supported package manager: ${package_manager}', bold_gray))
							println('Name: ${pm.get('name')!.to_str()}')
							println('Aliases: ${pm.get('alias')!.to_str()}')
							println('Executable: ${if pm.get('availability')!.to_bool() {
								pm.get('path')!.to_str()
							} else {
								'Unknown'
							}}')
						} else {
							println(formatted_string('Unable to detect ${package_manager} in supported package managers', red))
						}
					}
					println('')
				}
				'list-lsps' { list_all_supported_lsps()! }
				'lsp' {
					mut target_pms := cmd.flags.get_strings('lsp') or { [] }

					for lsp in target_pms {
						if mut lsp_object := tool_detector.get_lsp(lsp) {
							mut length := lsp_object.get('length')!.to_int()
							if length == 1 {
								println(formatted_string('Detected supported lsp: ${lsp}', bold_gray))
								println('Name: ${lsp_object.get('name')!.to_str()}')
								println('Languages: ${lsp_object.get('languages')!.to_array()}')
								println('Executable: ${if lsp_object.get('availability')!.to_bool() {
									lsp_object.get('path')!.to_str()
								} else {
									'Unknown'
								}}')
							} else {
								lsp_object.delete('length')
								mut counter := 0
								println(formatted_string('Detected supported lsps: ${lsp_object.keys()}', bold_gray))
								for _, language_lsp in lsp_object {
									println('Name: ${language_lsp.get('name')!.to_str()}')
									println('Languages: ${language_lsp.get('languages')!.to_array()}')
									println('Executable: ${if language_lsp.get('availability')!.to_bool() {
										language_lsp.get('path')!.to_str()
									} else {
										'Unknown'
									}}')

									if counter < length - 1 {
										println('')
									}
									counter++
								}
							}
						} else {
							println(formatted_string('Unable to detect ${lsp} in supported package managers', red))
						}
					}
					println('')
				}
				else { return }
			}
		}
	}
	commands.setup()
	commands.parse(args)

	elapsed_time := stopwatch.elapsed()
	println(formatted_string('Took: ${elapsed_time.microseconds()} µs (${elapsed_time.milliseconds()} ms)', bold_gray))
}
