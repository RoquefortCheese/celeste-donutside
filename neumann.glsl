#[compute]
#version 450

layout(local_size_x = 64, local_size_y = 64, local_size_z = 64) in;

layout(set = 0, binding = 0, std430) restrict buffer NeumannBuffer {
    float data[];
}
neumannbuffer;

// The code we want to execute in each invocation
void main() {
    my_data_buffer.data[gl_GlobalInvocationID.x] *= 2.;
}