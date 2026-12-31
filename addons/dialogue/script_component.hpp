#define COMPONENT dialogue
#define COMPONENT_BEAUTIFIED Dialogue
#include "\z\kolmip\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE
// #define ENABLE_PERFORMANCE_COUNTERS

#include "\z\kolmip\addons\main\script_macros.hpp"

#define MAX_CHOICES 12
#define SPEAKER_OFFICER 0
#define SPEAKER_PERSON 1
#define SPEAKER_SYSTEM 2
#define TALK_DISTANCE 10
#define SESSION_DISTANCE 15
#define OVERHEAD_TIME 5
#define WITNESS_RANGE 2000

// Changes of public trust
#define TRUST_KILLED -15
#define TRUST_WRONG_ARREST -8
#define TRUST_EMPTY_SEARCH -3
#define TRUST_PRESSURE -1
#define TRUST_APOLOGY 2
#define TRUST_CALMED 1
#define TRUST_KIND_RELEASE 2

#define IDD_DIALOGUE 78900
#define IDC_DIALOGUE_NAME 78901
#define IDC_DIALOGUE_STATUS 78902
#define IDC_DIALOGUE_HISTORY_GROUP 78903
#define IDC_DIALOGUE_HISTORY 78904
#define IDC_DIALOGUE_CHOICE 78910
