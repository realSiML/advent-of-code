package main

Grid2D :: struct($T: typeid) {
	width, height: int,
	data:          []T,
}

make_grid :: proc($T: typeid, width, height: int) -> Grid2D(T) {
	return Grid2D(T) {
		width = width,
		height = height,
		data = make([]T, width * height),
	}
}

grid_get :: proc(g: Grid2D($T), x, y: int) -> T {
	return g.data[y * g.width + x]
}

grid_set :: proc(g: Grid2D($T), x, y: int, val: T) {
	g.data[y * g.width + x] = val
}

delete_grid :: proc(g: Grid2D($T)) {
	delete(g.data)
}
