#define COMPONENT missions
#define COMPONENT_BEAUTIFIED Missions
#include "\z\kolmip\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define ENABLE_PERFORMANCE_COUNTERS

#include "\z\kolmip\addons\main\script_macros.hpp"

#define SCHEDULER_INTERVAL 2
#define MIN_SPAWN_INTERVAL 15
#define DEFAULT_ROAD_SEARCH_RADIUS 35
#define LOCATION_CATEGORIES ["residential", "slums", "luxury", "public_institution", "airport", "port", "industrial", "road"]
#define CLEANUP_PLAYER_DISTANCE 150
#define DISPATCH_RETRY_INTERVAL 15
#define DISPATCH_AUTO 0
#define DISPATCH_NEAREST 1
#define DISPATCH_MANUAL 2
