module language_registry

pub const builtin = [
	$embed_file('python.maple')
	$embed_file('lua.maple')
	$embed_file('julia.maple')
]
