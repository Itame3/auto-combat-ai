--Currently, I'm getting this from table data. Is there a better way?
aca_unit_data = {};

-------------------------------------------------------------------------------
---API functions for submods
---Note that this currently only applies to end-of-game chasing
---Use these functions if you need to tell this mod about additional units
---or to modify the behavior of existing units

---@param unit_type string the key from land_unit_table
function aca_unit_data:set_unit_type_to_melee_with_ammo(unit_type)
    if is_string(unit_type) then
        self._melee_with_ammo_unit_types[unit_type] = true
        self._hybrid_unit_types[unit_type] = nil
    end
end

---@param unit_type string the key from land_unit_table
function aca_unit_data:set_unit_type_to_hybrid(unit_type)
    if is_string(unit_type) then
        self._hybrid_unit_types[unit_type] = true
        self._melee_with_ammo_unit_types[unit_type] = nil
    end
end

---Call this function if there is a unit you don't want to be marked as a hybrid unit or a melee with ammo in this mod
---The default for all units with ammo, unless a submod tells this script otherwise
---@param unit_type string the key from land_unit_table
function aca_unit_data:set_unit_type_to_normal_ranged_type(unit_type)
    if is_string(unit_type) then
        self._melee_with_ammo_unit_types[unit_type] = nil
        self._hybrid_unit_types[unit_type] = nil
    end
end

-------------------------------------------------------------------------------

---@param unit_type string the key from land_unit_table
function aca_unit_data:is_unit_type_melee_with_ammo(unit_type)
    local result = false;
    if is_string(unit_type) then
        result = not not self._melee_with_ammo_unit_types[unit_type];
    end
    return result;
end

---@param unit_type string the key from land_unit_table
function aca_unit_data:is_unit_type_hybrid(unit_type)
    local result = false;
    if is_string(unit_type) then
        result = not not self._hybrid_unit_types[unit_type];
    end
    return result;
end

-------------------------------------------------------------------------------

--TOCONSIDER: ?maybe also make a table of units with flat firing arcs?
--            or, for lower hanging fruit, create a way to exclude flat firing arcs and just treat them as though they are melee
--TOCONSIDER: are the collision attack artillery (like Little Grom, etc) counted as hybrid units?


--from land_units_table, where primary ammo > 0  and  Ai Usage contains melee
--To see primary ammo > 0, use regex ^0*[1-9]\d*$
--note: some of these might be able to fire at will
aca_unit_data._melee_with_ammo_unit_types = {
    wh2_dlc09_tmb_mon_khemrian_warsphinx_0 = true,
    wh2_dlc09_tmb_mon_sepulchral_stalkers_0 = true,
    wh2_dlc10_def_cha_crone_4 = true,
    wh2_dlc10_hef_inf_the_storm_riders_ror_0 = true,
    wh2_dlc11_cst_cha_vampire_fleet_admiral_female_0 = true,
    wh2_dlc11_cst_cha_vampire_fleet_admiral_female_1 = true,
    wh2_dlc11_cst_cha_vampire_fleet_admiral_female_death_0 = true,
    wh2_dlc11_cst_cha_vampire_fleet_admiral_female_death_1 = true,
    wh2_dlc11_cst_cha_vampire_fleet_admiral_female_deeps_0 = true,
    wh2_dlc11_cst_cha_vampire_fleet_admiral_female_deeps_1 = true,
    wh2_dlc11_cst_mon_necrofex_colossus_0 = true,
    wh2_dlc11_cst_mon_necrofex_colossus_ror_0 = true,
    wh2_dlc11_cst_mon_rotting_leviathan_0 = true,
    wh2_dlc12_lzd_cha_skink_chief_red_crested_3 = true,
    wh2_dlc12_lzd_cha_skink_priest_beasts_4 = true,
    wh2_dlc12_lzd_cha_skink_priest_heavens_4 = true,
    wh2_dlc12_lzd_cha_tehenhauin_3 = true,
    wh2_dlc12_lzd_mon_ancient_stegadon_1 = true,
    wh2_dlc12_lzd_mon_ancient_stegadon_ror_0 = true,
    wh2_dlc12_lzd_mon_bastiladon_3 = true,
    wh2_dlc12_skv_cha_ikit_claw_2 = true,
    wh2_dlc12_skv_cha_warlock_master_2 = true,
    wh2_dlc12_skv_veh_doomwheel_ror_0 = true,
    wh2_dlc12_skv_veh_doomwheel_ror_tech_lab_0 = true,
    wh2_dlc14_def_cha_high_beastmaster_1 = true,
    wh2_dlc14_def_veh_bloodwrack_shrine_0 = true,
    wh2_dlc15_grn_mon_arachnarok_spider_waaagh_0 = true,
    wh2_dlc15_grn_mon_rogue_idol_ror_0 = true,
    wh2_dlc15_grn_veh_snotling_pump_wagon_0 = true,
    wh2_dlc15_grn_veh_snotling_pump_wagon_flappas_0 = true,
    wh2_dlc15_grn_veh_snotling_pump_wagon_roller_0 = true,
    wh2_dlc15_grn_veh_snotling_pump_wagon_ror_0 = true,
    wh2_dlc17_lzd_inf_chameleon_stalkers_0 = true,
    wh2_dlc17_lzd_inf_chameleon_stalkers_0_blessed = true,
    wh2_main_def_cha_death_hag_1 = true,
    wh2_main_def_cha_khainite_assassin_0 = true,
    wh2_main_hef_inf_lothern_sea_guard_0 = true,
    wh2_main_hef_inf_lothern_sea_guard_1 = true,
    wh2_main_lzd_cha_lord_mazdamundi_1 = true,
    wh2_main_lzd_cha_skink_chief_3 = true,
    wh2_main_lzd_cha_skink_priest_beasts_3 = true,
    wh2_main_lzd_cha_skink_priest_heavens_3 = true,
    wh2_main_lzd_mon_ancient_stegadon = true,
    wh2_main_lzd_mon_ancient_stegadon_blessed = true,
    wh2_main_lzd_mon_bastiladon_1 = true,
    wh2_main_lzd_mon_stegadon_1 = true,
    wh2_main_lzd_mon_stegadon_blessed_1 = true,
    wh2_main_skv_veh_doomwheel = true,
    wh2_twa01_grn_cha_goblin_great_shaman_3 = true,
    wh2_twa02_wef_cha_glade_captain_0 = true,
    wh2_twa02_wef_cha_glade_captain_2 = true,
    wh2_twa03_def_cha_rakarth_1 = true,
    wh3_dlc23_chd_cav_bull_centaurs_dual_axe_ror = true,
    wh3_dlc23_chd_cav_hobgoblin_wolf_raiders_bows = true,
    wh3_dlc23_chd_cav_hobgoblin_wolf_raiders_ror = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_death_bale_taurus = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_death_great_taurus = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_death_lammasu = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_fire_bale_taurus = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_fire_great_taurus = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_fire_lammasu = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_hashut_bale_taurus = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_hashut_great_taurus = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_hashut_lammasu = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_metal_bale_taurus = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_metal_great_taurus = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_metal_lammasu = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_death_bale_taurus = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_death_great_taurus = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_death_lammasu = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_fire_bale_taurus = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_fire_great_taurus = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_fire_lammasu = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_hashut_bale_taurus = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_hashut_great_taurus = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_hashut_lammasu = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_metal_bale_taurus = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_metal_great_taurus = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_metal_lammasu = true,
    wh3_dlc23_chd_inf_chaos_dwarf_blunderbusses = true,
    wh3_dlc23_chd_inf_chaos_dwarf_blunderbusses_ror = true,
    wh3_dlc23_chd_inf_chaos_dwarf_warriors_ror = true,
    wh3_dlc23_chd_inf_hobgoblin_sneaky_gits = true,
    wh3_dlc23_chd_inf_infernal_guard_fireglaives = true,
    wh3_dlc23_chd_inf_infernal_ironsworn = true,
    wh3_dlc24_cth_cha_saytang_the_watcher = true,
    wh3_dlc24_ksl_cha_druzhina = true,
    wh3_dlc24_ksl_cha_druzhina_warhorse = true,
    wh3_dlc24_ksl_cha_katarin_ice_court_sled = true,
    wh3_dlc25_dwf_inf_miners_1_summoned = true,
    wh3_dlc25_dwf_inf_slayer_pirates = true,
    wh3_dlc25_dwf_inf_slayer_pirates_ror = true,
    wh3_dlc25_emp_inf_nuln_ironsides_morr = true,
    wh3_dlc25_grn_mon_arachnarok_spider_boss = true,
    wh3_dlc25_grn_mon_rogue_idol_qb_boss = true,
    wh3_dlc26_grn_mon_arachnarok_spider_flinger = true,
    wh3_dlc26_ogr_mon_thundertusk = true,
    wh3_dlc27_nor_mon_dread_maw = true,
    wh3_dlc27_nor_mon_dread_maw_underground = true,
    wh3_dlc27_ogr_mon_thundertusk_boss = true,
    wh3_dlc29_cst_cha_vampire_fleet_admiral_female_undeath = true,
    wh3_dlc29_cst_cha_vampire_fleet_admiral_female_undeath_rotting_promethean = true,
    wh3_dlc29_cst_mon_necrofex_colossus_0_summoned = true,
    wh3_dlc29_tmb_mon_khemrian_warsphinx_0_summoned = true,
    wh3_main_ksl_inf_armoured_kossars_0 = true,
    wh3_main_ksl_inf_armoured_kossars_1 = true,
    wh3_main_ksl_inf_ice_guard_0 = true,
    wh3_main_ksl_inf_ice_guard_1 = true,
    wh3_main_ksl_inf_kossars_1 = true,
    wh3_main_nur_inf_plaguebearers_1 = true,
    wh3_main_nur_inf_plaguebearers_1_summoned = true,
    wh3_main_ogr_cha_hunter_1 = true,
    wh3_main_ogr_mon_stonehorn_1 = true,
    wh3_main_pro_ksl_inf_armoured_kossars_0 = true,
    wh3_main_pro_ksl_inf_armoured_kossars_1 = true,
    wh3_twa06_nur_inf_plaguebearers_ror_0 = true,
    wh3_twa10_ogr_inf_gnoblars_ror = true,
    wh_dlc04_emp_inf_free_company_militia_0 = true,
    wh_dlc05_wef_cha_glade_lord_2 = true,
    wh_dlc06_dwf_inf_norgrimlings_ironbreakers_0 = true,
    wh_dlc06_grn_mon_venom_queen_0 = true,
    wh_dlc08_grn_mon_arachnarok_spider_boss = true,
    wh_dlc08_nor_cav_marauder_warwolves_chariot_0 = true,
    wh_dlc08_nor_mon_war_mammoth_1 = true,
    wh_main_dwf_inf_ironbreakers = true,
    wh_main_grn_mon_arachnarok_spider_0 = true,
    wh_pro04_nor_mon_war_mammoth_ror_0 = true,
}

--note: some of these might be able to fire at will
--primary ammo > 0  and  Ai Usage not (range, gyrocopter, sky_, thunderbarge, melee - because we already got that)
--                  ?can probably search for contains hybrid and not melee?
--To see primary ammo > 0, use regex ^0*[1-9]\d*$
aca_unit_data._hybrid_unit_types = {
    wh2_dlc09_tmb_veh_skeleton_archer_chariot_0 = true,
    wh2_dlc10_hef_cha_alith_anar_0 = true,
    wh2_dlc10_hef_cha_alith_anar_summoned_0 = true,
    wh2_dlc10_hef_cha_alith_anar_summoned_1 = true,
    wh2_dlc10_hef_cha_handmaiden_0 = true,
    wh2_dlc10_hef_cha_shadow_walker = true,
    wh2_dlc11_cst_cha_luthor_harkon_0 = true,
    wh2_dlc11_cst_cha_luthor_harkon_1 = true,
    wh2_dlc11_cst_inf_count_noctilus_1 = true,
    wh2_dlc13_emp_cha_huntsmarshal_0 = true,
    wh2_dlc13_emp_cha_markus_wulfhart_0 = true,
    wh2_dlc13_emp_veh_steam_tank_driver_ror_0 = true,
    wh2_dlc13_lzd_mon_dread_saurian_1 = true,
    wh2_dlc13_lzd_mon_dread_saurian_ror_0 = true,
    wh2_dlc15_hef_cha_princess_6 = true,
    wh2_dlc16_wef_cha_sisters_of_twilight_0 = true,
    wh2_dlc16_wef_cha_sisters_of_twilight_1 = true,
    wh2_dlc17_lzd_cha_skink_oracle_troglodon_0 = true,
    wh2_dlc17_lzd_mon_troglodon_0 = true,
    wh2_dlc17_lzd_mon_troglodon_ror_0 = true,
    wh2_main_def_cav_cold_one_chariot = true,
    wh2_main_def_cha_dreadlord_0 = true,
    wh2_main_def_cha_dreadlord_1 = true,
    wh2_main_def_cha_dreadlord_2 = true,
    wh2_main_def_cha_dreadlord_4 = true,
    wh2_main_def_cha_dreadlord_5 = true,
    wh2_main_hef_cha_princess_0 = true,
    wh2_main_hef_cha_princess_1 = true,
    wh2_main_hef_cha_princess_3 = true,
    wh2_main_hef_cha_princess_4 = true,
    wh2_main_hef_cha_princess_5 = true,
    wh2_main_lzd_inf_skink_cohort_1 = true,
    wh2_main_lzd_inf_skink_cohort_1_blessed = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_death = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_fire = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_hashut = true,
    wh3_dlc23_chd_cha_daemonsmith_sorcerer_metal = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_death = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_fire = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_hashut = true,
    wh3_dlc23_chd_cha_sorcerer_prophet_metal = true,
    wh3_dlc23_chd_veh_iron_daemon = true,
    wh3_dlc23_chd_veh_iron_daemon_1dreadquake = true,
    wh3_dlc23_chd_veh_iron_daemon_ror = true,
    wh3_dlc23_chd_veh_iron_daemon_ror_1dreadquake = true,
    wh3_dlc23_chd_veh_skullcracker_1dreadquake = true,
    wh3_dlc23_neu_cha_ulrika = true,
    wh3_dlc23_neu_cha_ulrika_warhorse = true,
    wh3_dlc24_cth_cha_gate_master = true,
    wh3_dlc24_cth_cha_gate_master_warhorse = true,
    wh3_dlc24_ksl_cha_hag_witch_beast = true,
    wh3_dlc24_ksl_cha_hag_witch_death = true,
    wh3_dlc24_ksl_cha_hag_witch_hag = true,
    wh3_dlc24_ksl_cha_hag_witch_shadow = true,
    wh3_dlc24_ksl_cha_mother_ostankya = true,
    wh3_dlc24_ksl_inf_streltsi_ror = true,
    wh3_dlc24_tze_cha_blue_scribes = true,
    wh3_dlc26_kho_veh_skullcannon_ror = true,
    wh3_dlc29_tmb_veh_skeleton_archer_chariot_0_summoned = true,
    wh3_main_cth_cha_alchemist_2 = true,
    wh3_main_cth_cha_lord_magistrate_2 = true,
    wh3_main_kho_mon_soul_grinder_0 = true,
    wh3_main_kho_veh_skullcannon_0 = true,
    wh3_main_ksl_cha_ataman = true,
    wh3_main_ksl_inf_kossars_0 = true,
    wh3_main_ksl_inf_streltsi_0 = true,
    wh3_main_ksl_veh_heavy_war_sled_0 = true,
    wh3_main_ksl_veh_light_war_sled_0 = true,
    wh3_main_nur_cha_ku_gath_plaguefather_0 = true,
    wh3_main_ogr_cha_hunter_0 = true,
    wh3_main_ogr_inf_gnoblars_1 = true,
    wh3_main_ogr_inf_maneaters_3 = true,
    wh3_main_pro_ksl_inf_kossars_0 = true,
    wh3_main_pro_ksl_inf_kossars_1 = true,
    wh3_main_pro_ksl_inf_streltsi_0 = true,
    wh3_main_pro_tze_inf_blue_horrors_0 = true,
    wh3_main_tze_inf_blue_horrors_0 = true,
    wh3_main_tze_inf_blue_horrors_summoned_0 = true,
    wh3_main_tze_mon_soul_grinder_0 = true,
    wh3_twa06_ogr_inf_maneaters_ror_0 = true,
    wh3_twa10_cth_inf_peasant_archers_ror = true,
    wh3_twa10_tze_inf_blue_horrors_ror = true,
    wh_dlc05_wef_cha_female_glade_lord_2 = true,
    wh_dlc05_wef_cha_female_glade_lord_2_qb = true,
    wh_dlc05_wef_cha_female_glade_lord_3 = true,
    wh_dlc05_wef_cha_glade_lord_3 = true,
    wh_dlc05_wef_cha_orion_0 = true,
    wh_dlc06_dwf_inf_ekrund_miners_0 = true,
    wh_main_dwf_inf_miners_1 = true,
};