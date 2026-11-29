module tool_detector

import languages
import maple2

const language_registry = build_language_registry()

struct LanguageRegistry {
	aliases map[string]string
	languages ConfigFormat
}

fn build_language_registry() LanguageRegistry {
	mut alias_map := map[string]string{}
	mut language_map := ConfigFormat{}

	for language in languages.builtin {
		mut data := maple2.load(language.to_string(), true) or {
			eprintln('Failed to load file ${language.path} (error: ${err})')
			continue
		}
		name := data.get('name').to_str()

		exes := data.get('executables').to_array()
		mut availability := ?ExecutableStatus(none)
		for exe in exes {
			availability = check_availability(exe.to_str())
			if availability.available {
				break
			}
		}

		if availability != none {
			data['availability'] = availability.available
			if availability.path != none {
				data['path'] = availability.path
			}
		}

		aliases := data.get('aliases').to_array()
		for alias in aliases {
			alias_map[alias.to_str()] = name
		}

		language_map[name] = data
	}
	// println(default_registry)
	return LanguageRegistry{
		languages: language_map
		aliases: alias_map
	}
}

pub fn get_languages() ConfigFormat {
	return language_registry.languages
}

fn resolve_alias(alias string) ?string {
	return language_registry.aliases[alias] or { none }
}

@[inline; must_use]
pub fn get_language(target string) ?ConfigFormat {
	if target in language_registry.languages {
		return language_registry.languages.get(target).to_map()
	}

	if full_name := resolve_alias(target) {
		return language_registry.languages.get(full_name).to_map()
	}

	return none
}
