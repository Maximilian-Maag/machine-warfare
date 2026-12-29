class MW_TrojanState extends XComGameState_BaseObject;

// Per-pod state for the Trojan disguise (DESIGN.md, "Trojan disguise").
// Pods are the game's own AI groups (XComGameState_AIGroup), so the state is
// just the list of group object IDs that have seen through a disguise.
var array<int> AwareGroupIDs;

// Scanner groups whose scan is resolving on their next turn (Signal Jammer
// buys that one extra turn).
var array<int> ScanPendingGroupIDs;
