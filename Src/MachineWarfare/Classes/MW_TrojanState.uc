class MW_TrojanState extends XComGameState_BaseObject;

// Per-pod state for the Trojan disguise (DESIGN.md, "Trojan disguise").
// Pods are the game's own AI groups (XComGameState_AIGroup), so the state is
// just the list of group object IDs that have seen through a disguise.
var array<int> AwareGroupIDs;

// Pods that rolled a scanner for this mission. Rolled once at tactical
// start (difficulty-based odds, DESIGN.md "DECIDED"): rookies 1/6, veteran
// 1/5, commander 1/3, legend 1/2.
var array<int> ScannerGroupIDs;

// Scanner groups whose scan is resolving on their next turn (Signal Jammer
// buys that one extra turn).
var array<int> ScanPendingGroupIDs;

// Frames whose disguise is gone for this mission (scanner verdict, a pod
// with no matching member, or an attack). Cleared when the disguise is
// re-established.
var array<int> RevealedUnitIDs;
