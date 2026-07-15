# Standalone filesystem and storage

The filesystem model depends on an abstract block-storage protocol, not on a
kernel, disk driver, scheduler, or global RTOS state.

`Storage` defines read/write requests, responses, and an abstract block map.
`InMemory` supplies a finite executable implementation with soundness and
completeness proofs. `storageRefinement` is the protocol substitution boundary:
client properties are stated against storage behavior, and any executable
provider must prove its generated steps belong to that behavior.

`Model` defines a directory as file-to-block entries. Creating a file requires
fresh file and block identities; reads and writes emit storage requests without
mutating storage directly. `Consistent` requires unique file and block mappings,
and `fileSystem_consistent` proves it for every reachable filesystem state using
only filesystem transitions and the abstract storage request type.

The explicit dependency report contains required `BlockStorage` and optional
`Allocation` and `Synchronization` protocols. Its implementation dependency
list is empty. `VKernel/Examples/FileSystem.lean` runs a create followed by an
in-memory block write and checks the local consistency and stored value.
