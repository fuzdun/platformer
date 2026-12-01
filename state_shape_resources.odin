package main

import glm "core:math/linalg/glsl"
import "base:runtime"

SHAPE_FILENAME := [SHAPE]string {
    .CUBE = "basic_cube",
    .CYLINDER = "cylinder",
    .ICO = "icosphere",
    .DASH_BARRIER = "dash_barrier",
    .SLIDE_ZONE = "slide_zone",
    .ICE_CREAM = "ice_cream_cone",
    .CHAIR = "chair",
    .BOUNCY = "basic_cube",
    .FRANK = "frank",
    .SPIN_TRAIL = "spin_trail"
}

SHAPE_NAME := [SHAPE]string {
    .CUBE = "CUBE",
    .CYLINDER = "CYLINDER",
    .ICO = "ICO",
    .DASH_BARRIER = "DASH_BARRIER",
    .SLIDE_ZONE = "SLIDE_ZONE",
    .ICE_CREAM = "ICE_CREAM",
    .CHAIR = "CHAIR",
    .BOUNCY = "BOUNCY",
    .FRANK = "FRANK",
    .SPIN_TRAIL = "SPIN_TRAIL"
}

TEXT_VERTICES :: [4]Quad_Vertex4 {
    {{-1, -1, 0, 1}, {0, 0}},
    {{1, -1, 0, 1}, {1, 0}},
    {{-1, 1, 0, 1}, {0, 1}},
    {{1, 1, 0, 1}, {1, 1}}
}

BACKGROUND_VERTICES :: [4]Quad_Vertex {
    {{-1, -1, -1}, {0, 0}},
    {{1, -1, -1}, {1, 0}},
    {{-1, 1, -1}, {0, 1}},
    {{1, 1, -1}, {1, 1}},
}

PARTICLE_VERTICES :: [4]Quad_Vertex {
    {{-0.7, -0.7, 0.0}, {0, 0}},
    {{0.7, -0.7, 0.0}, {1, 0}},
    {{-0.7, 0.7, 0.0}, {0, 1}},
    {{0.7, 0.7, 0.0}, {1, 1}},
}

Shape_Resources :: struct {
    player_vertices: []Vertex,
    player_outline_indices: []u32,
    player_fill_indices: []u32,

    level_geometry: [SHAPE]Shape_Data,

    vertex_offsets: Vertex_Offsets,
    index_offsets: Index_Offsets
}

Vertex :: struct{
    pos: glm.vec3,
    uv: glm.vec2,
    normal: glm.vec3
}

Shape_Data :: struct {
    vertices: [dynamic]Vertex,
    indices: [dynamic]u32
}

Char_Tex :: struct {
    id: u32,
    size: glm.ivec2,
    bearing: glm.ivec2,
    next: u32
}

Vertex_Offsets :: [len(SHAPE)]u32

Index_Offsets :: [len(SHAPE)]u32

free_shape_resources :: proc(sr: Shape_Resources) {
    delete(sr.player_vertices)
    delete(sr.player_fill_indices)
    delete(sr.player_outline_indices)
}

triforce_tessellate_shape_data :: proc(sd: ^Shape_Data) {
    // out_vertices := make([dynamic]Vertex, alloc)
    // out_indices := make([dynamic]u32, alloc)
    // copy(out_vertices[:], sd.vertices[:])
    // copy(out_indices[:], sd.indices[:])
    // delete(sd.vertices)
    // delete(sd.indices)
    edge_map := make(map[u32]u32, context.temp_allocator)
    vc := u32(len(sd.vertices))
    init_indices_count := len(sd.indices)
    loops := 0
    for i := 0; i < init_indices_count && loops < 20; i += 3 {
        loops += 1
        new_indices: [3]u32
        for j in 0..<3 {
            idx1 := sd.indices[i + j]
            idx2 := sd.indices[i + (j + 1) % 3]
            edge_i := min(idx1, idx2) * vc + max(idx1, idx2)
            if edge_i not_in edge_map {
                edge_map[edge_i] = u32(len(sd.vertices))
                v1 := sd.vertices[idx1]
                v2 := sd.vertices[idx2]
                v := Vertex {
                    pos = (v1.pos + v2.pos) / 2.0,
                    uv = (v1.uv + v2.uv) / 2.0,
                    normal = (v1.normal + v2.normal) / 2.0
                }
                append(&sd.vertices, v)
            }
            new_indices[j] = edge_map[edge_i]
        }
        append(&sd.indices, new_indices[0], sd.indices[i + 1], new_indices[1])
        append(&sd.indices, new_indices[1], sd.indices[i + 2], new_indices[2])
        append(&sd.indices, new_indices[2], sd.indices[i],     new_indices[0])
        sd.indices[i]     = new_indices[0]
        sd.indices[i + 1] = new_indices[1]
        sd.indices[i + 2] = new_indices[2]
    }
    // out.vertices = out_vertices
    // out.indices = out_indices
    // return out
}



