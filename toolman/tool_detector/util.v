module tool_detector

import maple2
import os

// generated map from parsing .maple files
type ConfigFormat = map[string]maple2.ValueT

interface Registry {
	get_all() ConfigFormat
	get(target string) ?ConfigFormat
}

struct ExecutableStatus {
	pub:
		name string
		path ?string
		available bool
}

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


