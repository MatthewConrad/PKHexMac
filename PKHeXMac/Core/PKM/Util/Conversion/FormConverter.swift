//
//  FormConverter.swift
//  PKHeXMac
//
//  Created by Matthew Conrad on 12/29/26.
//

import Foundation

/// Retrieves localized form names for indicating ``SpeciesForm/form`` values.
enum FormConverter {
    /// Used to indicate that the form list is a single form, so no name is specified.
    static let empty: [String] = [""]

    static let mega = 804,
               megaX = 805,
               megaY = 806,
               megaZ = 1141

    static let alolan = 810,
               galarian = 1068

    static let gigantamax = 1069

    static let gulping = 1070,
               gorging = 1071

    static let lowKey = 1072

    // MARK: Alcremie

    static let rubyCream = 1073,
               matchaCream = 1074,
               mintCream = 1075,
               lemonCream = 1076,
               saltedCream = 1077,
               rubySwirl = 1078,
               caramelSwirl = 1079,
               rainbowSwirl = 1080,
               alcremieCountDecoration = 7,
               alcremieCountForms = 9,
               alcremieCountDifferent = alcremieCountForms * alcremieCountDecoration

    // MARK: Sw/Sh Forms

    static let iceFace = 1091,
               noIceFace = 1081,
               hangryMode = 1082,
               fullBellyMode = 1092,
               phony = 1098,
               antique = 1099,
               heroOfManyBattles = 1093,
               crowned = 1083,
               eternamax = 1084

    // MARK: Isle of Armor Forms

    static let singleStrike = 1086,
               rapidStrike = 1087

    // MARK: Crown Tundra Forms

    static let dada = 1088,
               iceRider = 1089,
               shadowRide = 1090

    // MARK: PLA Forms

    static let hisuan = 1094,
               lord = 1095,
               lady = 1096,
               legend = 1097

    // MARK: S/V Forms

    static let paldean = 1100,
               twoSegment = 1101,
               threeSegment = 1102,
               zero = 1103,
               heroPalafin = 1104,
               familyOfThree = 1105,
               familyOfFour = 1106,
               curly = 1106,
               droopy = 1107,
               stretchy = 1108,
               green = 1110,
               chest = 1111,
               roaming = 1112,
               apex = 1113,
               limited = 1114,
               sprinting = 1115,
               swimming = 1116,
               gliding = 1117,
               ultimate = 1118,
               lowPower = 1119,
               drive = 1120,
               aquatic = 1121,
               glide = 1122,
               paldeanCombat = 1123,
               paldeanBlaze = 1124,
               paldeanAqua = 1125,
               maskTeal = 1126,
               counterfeit = 1127,
               unremarkable = 1128,
               bloodmoon = 1129,
               maskWellspring = 1130,
               maskHearthflame = 1131,
               maskCornerstone = 1132,
               artisan = 1133,
               masterpiece = 1134,
               terastal = 1135,
               stellar = 1136,
               mediumVariety = 1137,
               smallVariety = 1138,
               largeVariety = 1139,
               jumpVariety = 1140
    
    // TODO: alllll functions
}
