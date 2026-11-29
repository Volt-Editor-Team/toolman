module tool_detector

import languages
import maple2

pub const language_registry = get_languages()

fn get_languages() ConfigFormat {
	mut res := ConfigFormat{}
	for language in languages.builtin {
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

@[inline; must_use]
pub fn get_language(target string) ?ConfigFormat {
	if target !in language_registry {
		return none
	}
	return language_registry.get(target).to_map()
}
