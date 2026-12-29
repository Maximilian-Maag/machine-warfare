class MW_GuardAnchor extends X2StrategyElementTemplate;

// A template object to hang module-level state on. Templates live for the
// whole process, so this is where the guard's listener instance is kept (the
// script language has no static variables).
var MW_ManipulatorGuard GuardInstance;
