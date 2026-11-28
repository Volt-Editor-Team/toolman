module tool_detector

import package_manager_registry
import maple2


pub fn get_package_managers() ConfigFormat {
	mut res := ConfigFormat{}
	for package in package_manager_registry.builtin {
		mut data := maple2.load(package.to_string(), true) or {
			eprintln('Failed to load file ${package.path} (error: ${err})')
			continue
		}

		system := data.get('os').to_array()
		if @OS !in system {
			continue
		}

		name := data.get('name').to_str()
		exe := data.get('executable').to_str()
		availability := check_availability(exe)
		data['availability'] = availability.available
		if availability.path != none {
			data['path'] = availability.path
		}
		res[name] = data
	}

	return res
}

