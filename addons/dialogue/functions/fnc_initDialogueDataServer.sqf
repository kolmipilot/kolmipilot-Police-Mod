#include "..\script_component.hpp"
/*
 * Author: kolmipilot
 * Fills the state table, the answers and the scenario questions.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Public: No
 */

// Allowed conversation states. Every change goes through FUNC(setStateServer).
private _active = ["awaiting_identity", "identity_provided", "database_check", "wanted_revealed", "cooperative", "uncooperative", "compliant", "flight", "hostile_escalation", "ended"];
GVAR(transitions) = createHashMapFromArray [
    ["created", ["pre_dialogue_check", "initial_contact", "ended"]],
    ["pre_dialogue_check", ["pre_dialogue_flight", "hostile_escalation", "initial_contact", "ended"]],
    ["pre_dialogue_flight", ["ended"]],
    ["initial_contact", _active],
    ["awaiting_identity", ["identity_provided", "uncooperative", "ended"]],
    ["identity_provided", _active],
    ["database_check", ["wanted_revealed", "cooperative", "ended"]],
    ["wanted_revealed", _active],
    ["cooperative", _active],
    ["uncooperative", _active],
    ["compliant", ["ended"]],
    ["flight", ["ended"]],
    ["hostile_escalation", ["ended"]],
    ["ended", ["initial_contact"]]
];

GVAR(statusKeys) = createHashMapFromArray [
    ["wanted_revealed", LSTRING(Status_Wanted)],
    ["cooperative", LSTRING(Status_Cooperative)],
    ["uncooperative", LSTRING(Status_Uncooperative)],
    ["identity_provided", LSTRING(Status_Identified)]
];

// Answers. One line of the group is picked at random.
GVAR(lines) = createHashMapFromArray [
    ["witness_saw", [
        LSTRING(Line_WitnessSaw_1),
        LSTRING(Line_WitnessSaw_2)
    ]],
    ["witness_nothing", [
        LSTRING(Line_WitnessNothing_1),
        LSTRING(Line_WitnessNothing_2)
    ]],
    ["witness_refuse", [
        LSTRING(Line_WitnessRefuse_1),
        LSTRING(Line_WitnessRefuse_2)
    ]],
    ["apology", [
        LSTRING(Line_Apology_1),
        LSTRING(Line_Apology_2)
    ]],
    ["warning", [
        LSTRING(Line_Warning_1),
        LSTRING(Line_Warning_2)
    ]],
    ["ticket", [
        LSTRING(Line_Ticket_1),
        LSTRING(Line_Ticket_2)
    ]],
    ["greeting_calm", [
        LSTRING(Line_GreetingCalm_1),
        LSTRING(Line_GreetingCalm_2),
        LSTRING(Line_GreetingCalm_3)
    ]],
    ["greeting_nervous", [
        LSTRING(Line_GreetingNervous_1),
        LSTRING(Line_GreetingNervous_2),
        LSTRING(Line_GreetingNervous_3)
    ]],
    ["greeting_rude", [
        LSTRING(Line_GreetingRude_1),
        LSTRING(Line_GreetingRude_2),
        LSTRING(Line_GreetingRude_3)
    ]],
    ["explain_ok", [
        LSTRING(Line_ExplainOk_1),
        LSTRING(Line_ExplainOk_2)
    ]],
    ["explain_rude", [
        LSTRING(Line_ExplainRude_1),
        LSTRING(Line_ExplainRude_2)
    ]],
    ["purpose_home", [
        LSTRING(Line_PurposeHome_1),
        LSTRING(Line_PurposeHome_2)
    ]],
    ["purpose_work", [
        LSTRING(Line_PurposeWork_1),
        LSTRING(Line_PurposeWork_2)
    ]],
    ["purpose_unclear", [
        LSTRING(Line_PurposeUnclear_1),
        LSTRING(Line_PurposeUnclear_2),
        LSTRING(Line_PurposeUnclear_3)
    ]],
    ["id_give", [
        LSTRING(Line_IdGive_1),
        LSTRING(Line_IdGive_2)
    ]],
    ["id_refuse", [
        LSTRING(Line_IdRefuse_1),
        LSTRING(Line_IdRefuse_2),
        LSTRING(Line_IdRefuse_3)
    ]],
    ["wanted_unaware", [
        LSTRING(Line_WantedUnaware_1),
        LSTRING(Line_WantedUnaware_2)
    ]],
    ["wanted_aware", [
        LSTRING(Line_WantedAware_1),
        LSTRING(Line_WantedAware_2),
        LSTRING(Line_WantedAware_3)
    ]],
    ["search_agree", [
        LSTRING(Line_SearchAgree_1),
        LSTRING(Line_SearchAgree_2)
    ]],
    ["search_refuse", [
        LSTRING(Line_SearchRefuse_1),
        LSTRING(Line_SearchRefuse_2)
    ]],
    ["search_excuse", [
        LSTRING(Line_SearchExcuse_1),
        LSTRING(Line_SearchExcuse_2)
    ]],
    ["calm_ok", [
        LSTRING(Line_CalmOk_1),
        LSTRING(Line_CalmOk_2)
    ]],
    ["calm_partly", [
        LSTRING(Line_CalmPartly_1),
        LSTRING(Line_CalmPartly_2)
    ]]
];

// Scenario questions with their possible answers.
{
    _x call FUNC(registerScenarioServer);
} forEach [
    ["wanted_vehicle", [
        [LSTRING(Question_WantedVehicle_1), [LSTRING(Answer_WantedVehicle_1_1), LSTRING(Answer_WantedVehicle_1_2)]],
        [LSTRING(Question_WantedVehicle_2), [LSTRING(Answer_WantedVehicle_2_1), LSTRING(Answer_WantedVehicle_2_2)]]
    ]],
    ["reckless_driving", [
        [LSTRING(Question_RecklessDriving_1), [LSTRING(Answer_RecklessDriving_1_1), LSTRING(Answer_RecklessDriving_1_2)]],
        [LSTRING(Question_RecklessDriving_2), [LSTRING(Answer_RecklessDriving_2_1), LSTRING(Answer_RecklessDriving_2_2)]],
        [LSTRING(Question_RecklessDriving_3), [LSTRING(Answer_RecklessDriving_3_1), LSTRING(Answer_RecklessDriving_3_2)]]
    ]],
    ["drug_dealing_seller", [
        [LSTRING(Question_DrugDealingSeller_1), [LSTRING(Answer_DrugDealingSeller_1_1), LSTRING(Answer_DrugDealingSeller_1_2)]],
        [LSTRING(Question_DrugDealingSeller_2), [LSTRING(Answer_DrugDealingSeller_2_1), LSTRING(Answer_DrugDealingSeller_2_2)]]
    ]],
    ["drug_dealing_buyer", [
        [LSTRING(Question_DrugDealingBuyer_1), [LSTRING(Answer_DrugDealingBuyer_1_1), LSTRING(Answer_DrugDealingBuyer_1_2)]],
        [LSTRING(Question_DrugDealingBuyer_2), [LSTRING(Answer_DrugDealingBuyer_2_1), LSTRING(Answer_DrugDealingBuyer_2_2)]]
    ]],
    ["theft", [
        [LSTRING(Question_Theft_1), [LSTRING(Answer_Theft_1_1), LSTRING(Answer_Theft_1_2)]],
        [LSTRING(Question_Theft_2), [LSTRING(Answer_Theft_2_1), LSTRING(Answer_Theft_2_2)]],
        [LSTRING(Question_Theft_3), [LSTRING(Answer_Theft_3_1), LSTRING(Answer_Theft_3_2)]]
    ]],
    ["gang_shooting", [
        [LSTRING(Question_GangShooting_1), [LSTRING(Answer_GangShooting_1_1), LSTRING(Answer_GangShooting_1_2)]],
        [LSTRING(Question_GangShooting_2), [LSTRING(Answer_GangShooting_2_1), LSTRING(Answer_GangShooting_2_2)]]
    ]],
    ["disturbance_debt_a", [
        [LSTRING(Question_Disturbance_1), [LSTRING(Answer_DisturbanceDebtA_1)]],
        [LSTRING(Question_Disturbance_2), [LSTRING(Answer_DisturbanceDebtA_2)]],
        [LSTRING(Question_Disturbance_3), [LSTRING(Answer_DisturbanceDebtA_3)]]
    ]],
    ["disturbance_debt_b", [
        [LSTRING(Question_Disturbance_1), [LSTRING(Answer_DisturbanceDebtB_1)]],
        [LSTRING(Question_Disturbance_2), [LSTRING(Answer_DisturbanceDebtB_2)]],
        [LSTRING(Question_Disturbance_3), [LSTRING(Answer_DisturbanceDebtB_3)]]
    ]],
    ["disturbance_parking_a", [
        [LSTRING(Question_Disturbance_1), [LSTRING(Answer_DisturbanceParkingA_1)]],
        [LSTRING(Question_Disturbance_2), [LSTRING(Answer_DisturbanceParkingA_2)]],
        [LSTRING(Question_Disturbance_3), [LSTRING(Answer_DisturbanceParkingA_3)]]
    ]],
    ["disturbance_parking_b", [
        [LSTRING(Question_Disturbance_1), [LSTRING(Answer_DisturbanceParkingB_1)]],
        [LSTRING(Question_Disturbance_2), [LSTRING(Answer_DisturbanceParkingB_2)]],
        [LSTRING(Question_Disturbance_3), [LSTRING(Answer_DisturbanceParkingB_3)]]
    ]],
    ["disturbance_noise_a", [
        [LSTRING(Question_Disturbance_1), [LSTRING(Answer_DisturbanceNoiseA_1)]],
        [LSTRING(Question_Disturbance_2), [LSTRING(Answer_DisturbanceNoiseA_2)]],
        [LSTRING(Question_Disturbance_3), [LSTRING(Answer_DisturbanceNoiseA_3)]]
    ]],
    ["disturbance_noise_b", [
        [LSTRING(Question_Disturbance_1), [LSTRING(Answer_DisturbanceNoiseB_1)]],
        [LSTRING(Question_Disturbance_2), [LSTRING(Answer_DisturbanceNoiseB_2)]],
        [LSTRING(Question_Disturbance_3), [LSTRING(Answer_DisturbanceNoiseB_3)]]
    ]],
    ["disturbance_jealousy_a", [
        [LSTRING(Question_Disturbance_1), [LSTRING(Answer_DisturbanceJealousyA_1)]],
        [LSTRING(Question_Disturbance_2), [LSTRING(Answer_DisturbanceJealousyA_2)]],
        [LSTRING(Question_Disturbance_3), [LSTRING(Answer_DisturbanceJealousyA_3)]]
    ]],
    ["disturbance_jealousy_b", [
        [LSTRING(Question_Disturbance_1), [LSTRING(Answer_DisturbanceJealousyB_1)]],
        [LSTRING(Question_Disturbance_2), [LSTRING(Answer_DisturbanceJealousyB_2)]],
        [LSTRING(Question_Disturbance_3), [LSTRING(Answer_DisturbanceJealousyB_3)]]
    ]]
];
