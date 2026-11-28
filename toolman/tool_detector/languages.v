module tool_detector

import language_registry
import maple2

pub fn get_languages() ConfigFormat {
	mut res := ConfigFormat{}
	for language in language_registry.builtin {
		mut data := maple2.load(language.to_string(), true) or {
			eprintln('Failed to load file ${language.path} (error: ${err})')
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
