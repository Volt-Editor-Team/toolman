module tool_detector


import lsps
import maple2

const lsp_registry = LspRegistry.new()

@[minify; noinit]
struct LspRegistry {
	language_map map[string][]string
	lsps ConfigFormat @[required]
}

@[comptime]
fn LspRegistry.new() LspRegistry {
	mut lsp_map := ConfigFormat{}
	mut language_map := map[string][]string{}

	for lsp in lsps.builtin {
		mut data := maple2.load(lsp.to_string(), true) or {
			eprintln('Failed to load file ${lsp.path} (error: ${err})')
			continue
		}

		name := data.get('name').to_str()
		exe := data.get('executable').to_str()
		availability := check_availability(exe)
		data['availability'] = availability.available
		if availability.path != none {
			data['path'] = availability.path
		}

		languages := data.get('languages').to_array()

		for language in languages {
			if language.to_str() !in language_map {
				language_map[language.to_str()] = []string{}
			}
			language_map[language.to_str()] << name
		}

		lsp_map[name] = data
	}

	return LspRegistry{
		lsps: lsp_map
		language_map: language_map
	}
}

@[inline; noalloc; must_use]
fn (registry LspRegistry) get_all() ConfigFormat {
	return registry.lsps
}

@[inline; noalloc; must_use]
fn (registry LspRegistry) get(target string) ?ConfigFormat {
	if target in registry.lsps {
		mut result := registry.lsps.get(target).to_map()
		result['length'] = 1
		return result
	}

	if target in registry.language_map {
		found_lsps := registry.language_map[target]
		if found_lsps.len == 1 {
			mut result := registry.lsps.get(found_lsps.first()).to_map()
			result['length'] = 1
			return result
		} else {
			mut result := ConfigFormat{}
			for lsp_name in found_lsps {
				result[lsp_name] = registry.lsps.get(lsp_name).to_map()
			}
			result['length'] = found_lsps.len
			return result
		}
	}

	if full_name := language_registry.resolve_alias(target) {
		if full_name in registry.language_map {
			found_lsps := registry.language_map[full_name]
			if found_lsps.len == 1 {
				mut result := registry.lsps.get(found_lsps.first()).to_map()
				result['length'] = 1
				return result
			} else {
				mut result := ConfigFormat{}
				for lsp_name in found_lsps {
					result[lsp_name] = registry.lsps.get(lsp_name).to_map()
				}
				result['length'] = found_lsps.len
				return result
			}
		}
	}

	return none
}


