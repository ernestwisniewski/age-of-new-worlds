# Hex inspection fixtures

[Reference assessments](reference_assessments.json) cover each terrain type
with and without a river, individual and combined resources, and four
mixed-resource cases where order matters.

Rust tests compare classification, scores, recommendations and ordered tags
for 980 cases. The 910 valid map cases also check base yields. River alone
is invalid as a base terrain, so the remaining 70 have no canonical yield.
Separate tests cover resource visibility and improvement availability.

Keep expected results independent of the Rust query.
See [fixture generation](../../../docs/parity/README.md#hex-inspection-vectors)
for the source of the expected values.
