module tool_detector

import maple2
import language_registry
import os

struct ExecutableStatus {
	pub:
		name string
		path ?string
		available bool
}

// generated map from parsing .maple files
type ConfigFormat = map[string]maple2.ValueT

fn check_availability(search string) ExecutableStatus {
	if path := os.find_abs_path_of_executable(search) {
		return ExecutableStatus {
			name: search
			path: path
			available: true
		}
	} else {
		return ExecutableStatus {
			name: search
			path: none
			available: false
		}
	}
}

pub fn get_languages() ConfigFormat {
	mut res := map[string]maple2.ValueT{}
	for language in language_registry.builtin {
		mut data := maple2.load(language.to_string(), true) or {
			eprintln('Failed to load file ${language.path} (error: ${err})')
			continue
		}
		name := data.get('name').to_str()
		availability := check_availability(name)
		data['availability'] = availability.available
		if availability.path != none {
			data['path'] = availability.path
		}
		res[name] = data
	}

	return res
}
