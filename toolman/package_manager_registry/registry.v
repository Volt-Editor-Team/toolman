module package_manager_registry

pub const builtin = [
	$embed_file('homebrew.maple'),
	$embed_file('winget.maple')

]
