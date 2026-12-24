module tool_detector

import package_managers
import maple

pub const package_manager_registry = PackageManagerRegistry.new()

@[minify; noinit]
struct PackageManagerRegistry implements Registry {
	package_managers ConfigFormat @[required]
}

@[comptime]
fn PackageManagerRegistry.new() PackageManagerRegistry {
	mut res := ConfigFormat{}
	for package in package_managers.builtin {
		mut data := maple.load(package.to_string(), true) or {
			eprintln('Failed to load file ${package.path} (error: ${err})')
			continue
		}

		system := data.get('os') or { continue }.to_array()
		if @OS !in system {
			continue
		}

		name := data.get('name') or { continue }.to_str()
		exe := data.get('executable') or { continue }.to_str()
		availability := check_availability(exe)
		data['availability'] = availability.available
		if availability.path != none {
			data['path'] = availability.path
		}
		res[name] = data
	}

	return PackageManagerRegistry{
		package_managers: res
	}
}

@[inline; must_use]
fn (registry PackageManagerRegistry) get_all() ConfigFormat {
	return registry.package_managers
}

@[inline; must_use]
fn (registry PackageManagerRegistry) get(target string) ?ConfigFormat {
	if target in registry.package_managers {
		return registry.package_managers.get(target) or { return none }.to_map()
	}
	return none
}
