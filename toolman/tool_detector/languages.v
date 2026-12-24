module tool_detector

import languages
import maple

const language_registry = LanguageRegistry.new()

@[minify; noinit]
struct LanguageRegistry implements Registry {
	aliases   map[string]string
	languages ConfigFormat @[required]
}

@[comptime]
fn LanguageRegistry.new() LanguageRegistry {
	mut alias_map := map[string]string{}
	mut language_map := ConfigFormat{}

	for language in languages.builtin {
		mut data := maple.load(language.to_string(), true) or {
			eprintln('Failed to load file ${language.path} (error: ${err})')
			continue
		}
		name := data.get('name') or { continue }.to_str()

		exes := data.get('executables') or { continue }.to_array()
		mut availability := ?ExecutableStatus(none)
		for exe in exes {
			availability = check_availability(exe.to_str())
			if availability or { continue }.available {
				break
			}
		}

		if availability != none {
			data['availability'] = availability.available
			if availability.path != none {
				data['path'] = availability.path
			}
		}

		aliases := data.get('aliases') or { continue }.to_array()
		for alias in aliases {
			alias_map[alias.to_str()] = name
		}

		language_map[name] = data
	}
	// println(default_registry)
	return LanguageRegistry{
		languages: language_map
		aliases:   alias_map
	}
}

@[inline; must_use]
fn (registry LanguageRegistry) resolve_alias(alias string) ?string {
	return language_registry.aliases[alias] or { none }
}

@[inline; must_use]
fn (registry LanguageRegistry) get_all() ConfigFormat {
	return registry.languages
}

@[inline; must_use]
fn (registry LanguageRegistry) get(target string) ?ConfigFormat {
	if target in registry.languages {
		return registry.languages.get(target) or { return none }.to_map()
	}

	if full_name := registry.resolve_alias(target) {
		return registry.languages.get(full_name) or { return none }.to_map()
	}

	return none
}
