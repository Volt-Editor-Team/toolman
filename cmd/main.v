module main

import cli
import v.vmod
import os
import toolman.tool_detector

// TODO: add language flag for checking single langauge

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
				name:        'languages'
				alias: 'lang'
				description: 'Show languages'
				execute:     fn (cmd cli.Command) ! {
					languages := tool_detector.get_languages()

					mut content := []string{cap: languages.len}
					mut longest_path := 0 // longest string in last column to get first row separator to stretch far enough
					for lang, config in languages {
						availability_str := if config.get('availability').to_bool() { 'FOUND' } else { 'NOT FOUND' }
						path_str := if 'path' in config.to_map() { config.get('path').to_str() } else { '' }
						longest_path = if path_str.len > longest_path { path_str.len } else { longest_path }
						content << '${lang:-15} ${availability_str:-12} ${path_str}'
					}
					println('')
					println('${'NAME':-15} ${'STATUS':-12} PATH')
					println('-'.repeat(29 + longest_path)) // 15 (name) + 1 (space) + 12 (status) + 1 (space)
					for row in content {
						println(row)
					}
					println('')
				}
			},
			cli.Command{
				name:        'package-managers'
				alias: 'pm'
				description: 'Show Package Managers'
				execute:     fn (cmd cli.Command) ! {
					packages := tool_detector.get_package_managers()

					mut content := []string{cap: packages.len}
					mut longest_path := 0 // longest string in last column to get first row separator to stretch far enough
					for package, config in packages {
						availability_str := if config.get('availability').to_bool() { 'FOUND' } else { 'NOT FOUND' }
						path_str := if 'path' in config.to_map() { config.get('path').to_str() } else { '' }
						longest_path = if path_str.len > longest_path { path_str.len } else { longest_path }
						content << '${package:-15} ${availability_str:-12} ${path_str}'
					}
					println('')
					println('${'NAME':-15} ${'STATUS':-12} PATH')
					println('-'.repeat(29 + longest_path)) // 15 (name) + 1 (space) + 12 (status) + 1 (space)
					for row in content {
						println(row)
					}
					println('')
				}
			},
		]
	}
	commands.setup()
	commands.parse(args)
}
