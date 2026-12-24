module tool_detector

@[inline; must_use]
pub fn get_languages() ConfigFormat {
	return language_registry.get_all()
}

@[inline; must_use]
pub fn get_language(target string) ?ConfigFormat {
	return language_registry.get(target)
}

@[inline; must_use]
pub fn get_package_managers() ConfigFormat {
	return package_manager_registry.get_all()
}

@[inline; must_use]
pub fn get_package_manager(target string) ?ConfigFormat {
	return package_manager_registry.get(target)
}

@[inline; must_use]
pub fn get_lsps() ConfigFormat {
	return lsp_registry.get_all()
}

@[inline; must_use]
pub fn get_lsp(target string) ?ConfigFormat {
	return lsp_registry.get(target)
}
