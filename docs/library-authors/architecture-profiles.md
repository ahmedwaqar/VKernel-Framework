# Architecture-profile author guide

Applies to **VKernel 0.1.0**.

An architecture profile describes placement, permitted interaction, trust, and
fault boundaries; it does not change core transition semantics. Start from
`VKernel.Architecture` and define agents, roles, domains, and explicit permitted
flows. Reuse standalone protocols for services instead of embedding scheduler,
filesystem, or IPC behavior in the profile.

For each profile:

1. assign every modeled agent and resource to a domain;
2. state permitted request, reply, interrupt, and shared-resource paths;
3. record enforcement, scheduler, fault, and hardware assumptions explicitly;
4. compose only the components needed for the claimed property;
5. choose the exact claims—spatial frame, observational noninterference,
   temporal isolation, authority preservation, or fault containment;
6. produce an interference report listing scope, observations, assumptions,
   covered channels, proof evidence, and unresolved obligations;
7. add a negative model showing that architecture declarations alone do not
   establish the desired property.

The compiling `VKernel.Examples.ArchitectureProfiles` module demonstrates
monolithic, microkernel, and partitioned constructions with the same APIs. Its
boundary excludes DMA, cache effects, weak memory, shared devices, and crashes;
therefore its theorems must not be presented as covering those channels. See the
[profile case study](../case-studies/architecture-profiles.md) and
[isolation definitions](../concepts/isolation.md).
