# frozen_string_literal: true

module Docaru
  # ISO 3166-1: alpha-2 code, alpha-3 code, and the phrasing a reader would
  # actually use, including the definite article where English wants one
  # ("from the United Kingdom", not "from United Kingdom"). Shared by the static
  # generator and the web app so the two never drift.
  #
  # The whole standard rather than a shortlist, because the two things this list
  # feeds want opposite sizes. The vault has to hold a birth certificate from
  # anywhere, and offering somebody the countries that happen to have renewal
  # rules written for them is the wrong list entirely — while the set of
  # playbook pages worth putting in front of a crawler is small and comes from
  # the dataset. Those were one list once, so widening the picker would have
  # widened the crawl surface to every country times every rule. They are
  # separate now: this names countries, `Rule#origins` decides which pages are
  # worth indexing.
  #
  # Alpha-3 lives here because the passport MRZ is written in it, and mapping it
  # back to alpha-2 is country data rather than anything to do with passports.
  module Countries
    # alpha-2 => [ alpha-3, English name ]
    ISO = {
      "AD" => [ "AND", "Andorra" ],
      "AE" => [ "ARE", "the United Arab Emirates" ],
      "AF" => [ "AFG", "Afghanistan" ],
      "AG" => [ "ATG", "Antigua and Barbuda" ],
      "AI" => [ "AIA", "Anguilla" ],
      "AL" => [ "ALB", "Albania" ],
      "AM" => [ "ARM", "Armenia" ],
      "AO" => [ "AGO", "Angola" ],
      "AQ" => [ "ATA", "Antarctica" ],
      "AR" => [ "ARG", "Argentina" ],
      "AS" => [ "ASM", "American Samoa" ],
      "AT" => [ "AUT", "Austria" ],
      "AU" => [ "AUS", "Australia" ],
      "AW" => [ "ABW", "Aruba" ],
      "AX" => [ "ALA", "the Åland Islands" ],
      "AZ" => [ "AZE", "Azerbaijan" ],
      "BA" => [ "BIH", "Bosnia and Herzegovina" ],
      "BB" => [ "BRB", "Barbados" ],
      "BD" => [ "BGD", "Bangladesh" ],
      "BE" => [ "BEL", "Belgium" ],
      "BF" => [ "BFA", "Burkina Faso" ],
      "BG" => [ "BGR", "Bulgaria" ],
      "BH" => [ "BHR", "Bahrain" ],
      "BI" => [ "BDI", "Burundi" ],
      "BJ" => [ "BEN", "Benin" ],
      "BL" => [ "BLM", "Saint Barthélemy" ],
      "BM" => [ "BMU", "Bermuda" ],
      "BN" => [ "BRN", "Brunei" ],
      "BO" => [ "BOL", "Bolivia" ],
      "BQ" => [ "BES", "the Caribbean Netherlands" ],
      "BR" => [ "BRA", "Brazil" ],
      "BS" => [ "BHS", "the Bahamas" ],
      "BT" => [ "BTN", "Bhutan" ],
      "BV" => [ "BVT", "Bouvet Island" ],
      "BW" => [ "BWA", "Botswana" ],
      "BY" => [ "BLR", "Belarus" ],
      "BZ" => [ "BLZ", "Belize" ],
      "CA" => [ "CAN", "Canada" ],
      "CC" => [ "CCK", "the Cocos (Keeling) Islands" ],
      "CD" => [ "COD", "the Democratic Republic of the Congo" ],
      "CF" => [ "CAF", "the Central African Republic" ],
      "CG" => [ "COG", "the Republic of the Congo" ],
      "CH" => [ "CHE", "Switzerland" ],
      "CI" => [ "CIV", "Côte d'Ivoire" ],
      "CK" => [ "COK", "the Cook Islands" ],
      "CL" => [ "CHL", "Chile" ],
      "CM" => [ "CMR", "Cameroon" ],
      "CN" => [ "CHN", "China" ],
      "CO" => [ "COL", "Colombia" ],
      "CR" => [ "CRI", "Costa Rica" ],
      "CU" => [ "CUB", "Cuba" ],
      "CV" => [ "CPV", "Cape Verde" ],
      "CW" => [ "CUW", "Curaçao" ],
      "CX" => [ "CXR", "Christmas Island" ],
      "CY" => [ "CYP", "Cyprus" ],
      "CZ" => [ "CZE", "Czechia" ],
      "DE" => [ "DEU", "Germany" ],
      "DJ" => [ "DJI", "Djibouti" ],
      "DK" => [ "DNK", "Denmark" ],
      "DM" => [ "DMA", "Dominica" ],
      "DO" => [ "DOM", "the Dominican Republic" ],
      "DZ" => [ "DZA", "Algeria" ],
      "EC" => [ "ECU", "Ecuador" ],
      "EE" => [ "EST", "Estonia" ],
      "EG" => [ "EGY", "Egypt" ],
      "EH" => [ "ESH", "Western Sahara" ],
      "ER" => [ "ERI", "Eritrea" ],
      "ES" => [ "ESP", "Spain" ],
      "ET" => [ "ETH", "Ethiopia" ],
      "FI" => [ "FIN", "Finland" ],
      "FJ" => [ "FJI", "Fiji" ],
      "FK" => [ "FLK", "the Falkland Islands" ],
      "FM" => [ "FSM", "Micronesia" ],
      "FO" => [ "FRO", "the Faroe Islands" ],
      "FR" => [ "FRA", "France" ],
      "GA" => [ "GAB", "Gabon" ],
      "GB" => [ "GBR", "the United Kingdom" ],
      "GD" => [ "GRD", "Grenada" ],
      "GE" => [ "GEO", "Georgia" ],
      "GF" => [ "GUF", "French Guiana" ],
      "GG" => [ "GGY", "Guernsey" ],
      "GH" => [ "GHA", "Ghana" ],
      "GI" => [ "GIB", "Gibraltar" ],
      "GL" => [ "GRL", "Greenland" ],
      "GM" => [ "GMB", "the Gambia" ],
      "GN" => [ "GIN", "Guinea" ],
      "GP" => [ "GLP", "Guadeloupe" ],
      "GQ" => [ "GNQ", "Equatorial Guinea" ],
      "GR" => [ "GRC", "Greece" ],
      "GS" => [ "SGS", "South Georgia and the South Sandwich Islands" ],
      "GT" => [ "GTM", "Guatemala" ],
      "GU" => [ "GUM", "Guam" ],
      "GW" => [ "GNB", "Guinea-Bissau" ],
      "GY" => [ "GUY", "Guyana" ],
      "HK" => [ "HKG", "Hong Kong" ],
      "HM" => [ "HMD", "Heard Island and McDonald Islands" ],
      "HN" => [ "HND", "Honduras" ],
      "HR" => [ "HRV", "Croatia" ],
      "HT" => [ "HTI", "Haiti" ],
      "HU" => [ "HUN", "Hungary" ],
      "ID" => [ "IDN", "Indonesia" ],
      "IE" => [ "IRL", "Ireland" ],
      "IL" => [ "ISR", "Israel" ],
      "IM" => [ "IMN", "the Isle of Man" ],
      "IN" => [ "IND", "India" ],
      "IO" => [ "IOT", "the British Indian Ocean Territory" ],
      "IQ" => [ "IRQ", "Iraq" ],
      "IR" => [ "IRN", "Iran" ],
      "IS" => [ "ISL", "Iceland" ],
      "IT" => [ "ITA", "Italy" ],
      "JE" => [ "JEY", "Jersey" ],
      "JM" => [ "JAM", "Jamaica" ],
      "JO" => [ "JOR", "Jordan" ],
      "JP" => [ "JPN", "Japan" ],
      "KE" => [ "KEN", "Kenya" ],
      "KG" => [ "KGZ", "Kyrgyzstan" ],
      "KH" => [ "KHM", "Cambodia" ],
      "KI" => [ "KIR", "Kiribati" ],
      "KM" => [ "COM", "the Comoros" ],
      "KN" => [ "KNA", "Saint Kitts and Nevis" ],
      "KP" => [ "PRK", "North Korea" ],
      "KR" => [ "KOR", "South Korea" ],
      "KW" => [ "KWT", "Kuwait" ],
      "KY" => [ "CYM", "the Cayman Islands" ],
      "KZ" => [ "KAZ", "Kazakhstan" ],
      "LA" => [ "LAO", "Laos" ],
      "LB" => [ "LBN", "Lebanon" ],
      "LC" => [ "LCA", "Saint Lucia" ],
      "LI" => [ "LIE", "Liechtenstein" ],
      "LK" => [ "LKA", "Sri Lanka" ],
      "LR" => [ "LBR", "Liberia" ],
      "LS" => [ "LSO", "Lesotho" ],
      "LT" => [ "LTU", "Lithuania" ],
      "LU" => [ "LUX", "Luxembourg" ],
      "LV" => [ "LVA", "Latvia" ],
      "LY" => [ "LBY", "Libya" ],
      "MA" => [ "MAR", "Morocco" ],
      "MC" => [ "MCO", "Monaco" ],
      "MD" => [ "MDA", "Moldova" ],
      "ME" => [ "MNE", "Montenegro" ],
      "MF" => [ "MAF", "Saint Martin" ],
      "MG" => [ "MDG", "Madagascar" ],
      "MH" => [ "MHL", "the Marshall Islands" ],
      "MK" => [ "MKD", "North Macedonia" ],
      "ML" => [ "MLI", "Mali" ],
      "MM" => [ "MMR", "Myanmar" ],
      "MN" => [ "MNG", "Mongolia" ],
      "MO" => [ "MAC", "Macao" ],
      "MP" => [ "MNP", "the Northern Mariana Islands" ],
      "MQ" => [ "MTQ", "Martinique" ],
      "MR" => [ "MRT", "Mauritania" ],
      "MS" => [ "MSR", "Montserrat" ],
      "MT" => [ "MLT", "Malta" ],
      "MU" => [ "MUS", "Mauritius" ],
      "MV" => [ "MDV", "the Maldives" ],
      "MW" => [ "MWI", "Malawi" ],
      "MX" => [ "MEX", "Mexico" ],
      "MY" => [ "MYS", "Malaysia" ],
      "MZ" => [ "MOZ", "Mozambique" ],
      "NA" => [ "NAM", "Namibia" ],
      "NC" => [ "NCL", "New Caledonia" ],
      "NE" => [ "NER", "Niger" ],
      "NF" => [ "NFK", "Norfolk Island" ],
      "NG" => [ "NGA", "Nigeria" ],
      "NI" => [ "NIC", "Nicaragua" ],
      "NL" => [ "NLD", "the Netherlands" ],
      "NO" => [ "NOR", "Norway" ],
      "NP" => [ "NPL", "Nepal" ],
      "NR" => [ "NRU", "Nauru" ],
      "NU" => [ "NIU", "Niue" ],
      "NZ" => [ "NZL", "New Zealand" ],
      "OM" => [ "OMN", "Oman" ],
      "PA" => [ "PAN", "Panama" ],
      "PE" => [ "PER", "Peru" ],
      "PF" => [ "PYF", "French Polynesia" ],
      "PG" => [ "PNG", "Papua New Guinea" ],
      "PH" => [ "PHL", "the Philippines" ],
      "PK" => [ "PAK", "Pakistan" ],
      "PL" => [ "POL", "Poland" ],
      "PM" => [ "SPM", "Saint Pierre and Miquelon" ],
      "PN" => [ "PCN", "the Pitcairn Islands" ],
      "PR" => [ "PRI", "Puerto Rico" ],
      "PS" => [ "PSE", "Palestine" ],
      "PT" => [ "PRT", "Portugal" ],
      "PW" => [ "PLW", "Palau" ],
      "PY" => [ "PRY", "Paraguay" ],
      "QA" => [ "QAT", "Qatar" ],
      "RE" => [ "REU", "Réunion" ],
      "RO" => [ "ROU", "Romania" ],
      "RS" => [ "SRB", "Serbia" ],
      "RU" => [ "RUS", "Russia" ],
      "RW" => [ "RWA", "Rwanda" ],
      "SA" => [ "SAU", "Saudi Arabia" ],
      "SB" => [ "SLB", "the Solomon Islands" ],
      "SC" => [ "SYC", "the Seychelles" ],
      "SD" => [ "SDN", "Sudan" ],
      "SE" => [ "SWE", "Sweden" ],
      "SG" => [ "SGP", "Singapore" ],
      "SH" => [ "SHN", "Saint Helena" ],
      "SI" => [ "SVN", "Slovenia" ],
      "SJ" => [ "SJM", "Svalbard and Jan Mayen" ],
      "SK" => [ "SVK", "Slovakia" ],
      "SL" => [ "SLE", "Sierra Leone" ],
      "SM" => [ "SMR", "San Marino" ],
      "SN" => [ "SEN", "Senegal" ],
      "SO" => [ "SOM", "Somalia" ],
      "SR" => [ "SUR", "Suriname" ],
      "SS" => [ "SSD", "South Sudan" ],
      "ST" => [ "STP", "São Tomé and Príncipe" ],
      "SV" => [ "SLV", "El Salvador" ],
      "SX" => [ "SXM", "Sint Maarten" ],
      "SY" => [ "SYR", "Syria" ],
      "SZ" => [ "SWZ", "Eswatini" ],
      "TC" => [ "TCA", "the Turks and Caicos Islands" ],
      "TD" => [ "TCD", "Chad" ],
      "TF" => [ "ATF", "the French Southern Territories" ],
      "TG" => [ "TGO", "Togo" ],
      "TH" => [ "THA", "Thailand" ],
      "TJ" => [ "TJK", "Tajikistan" ],
      "TK" => [ "TKL", "Tokelau" ],
      "TL" => [ "TLS", "Timor-Leste" ],
      "TM" => [ "TKM", "Turkmenistan" ],
      "TN" => [ "TUN", "Tunisia" ],
      "TO" => [ "TON", "Tonga" ],
      "TR" => [ "TUR", "Turkey" ],
      "TT" => [ "TTO", "Trinidad and Tobago" ],
      "TV" => [ "TUV", "Tuvalu" ],
      "TW" => [ "TWN", "Taiwan" ],
      "TZ" => [ "TZA", "Tanzania" ],
      "UA" => [ "UKR", "Ukraine" ],
      "UG" => [ "UGA", "Uganda" ],
      "UM" => [ "UMI", "the United States Minor Outlying Islands" ],
      "US" => [ "USA", "the United States" ],
      "UY" => [ "URY", "Uruguay" ],
      "UZ" => [ "UZB", "Uzbekistan" ],
      "VA" => [ "VAT", "the Vatican" ],
      "VC" => [ "VCT", "Saint Vincent and the Grenadines" ],
      "VE" => [ "VEN", "Venezuela" ],
      "VG" => [ "VGB", "the British Virgin Islands" ],
      "VI" => [ "VIR", "the United States Virgin Islands" ],
      "VN" => [ "VNM", "Vietnam" ],
      "VU" => [ "VUT", "Vanuatu" ],
      "WF" => [ "WLF", "Wallis and Futuna" ],
      "WS" => [ "WSM", "Samoa" ],
      "YE" => [ "YEM", "Yemen" ],
      "YT" => [ "MYT", "Mayotte" ],
      "ZA" => [ "ZAF", "South Africa" ],
      "ZM" => [ "ZMB", "Zambia" ],
      "ZW" => [ "ZWE", "Zimbabwe" ]
    }.freeze

    # alpha-2 => English name, article included.
    NAMES = ISO.transform_values(&:last).freeze

    # alpha-3 => alpha-2, for reading the MRZ.
    ALPHA3 = ISO.to_h { |code, (alpha3, _name)| [ alpha3, code ] }.freeze

    # Unknown codes fall back to the code itself rather than raising: a rule for
    # a country nobody has added a name for should still render.
    #
    # @param code [#to_s] alpha-2 code, any case
    # @return [String] e.g. +"the United Kingdom"+, or +code.to_s+ when unknown
    def self.name(code) = NAMES.fetch(code.to_s.upcase, code.to_s)

    # Heading form: drops the leading article so "the United Kingdom" reads as
    # "United Kingdom" in a list or a chip. Deliberately does not call capitalize
    # — the names are already correctly cased, and capitalize would downcase the
    # rest of the string, turning "United Kingdom" into "United kingdom".
    #
    # @param code [#to_s] alpha-2 code, any case
    # @return [String] e.g. +"United Kingdom"+
    def self.title(code) = name(code).delete_prefix("the ")

    # Every code, ordered the way somebody reading a list of 249 of them expects.
    # Sorted on the title so the article does not bury half the list under T, and
    # with accents stripped for the comparison only — a plain sort puts Côte
    # d'Ivoire and Åland after Zimbabwe, which is where nobody will look.
    #
    # @return [Array<String>] every alpha-2 code, ordered by accent-stripped {.title}
    def self.all
      ISO.keys.sort_by { |code| title(code).unicode_normalize(:nfd).gsub(/\p{Mn}/, "") }
    end

    # nil rather than a guess for anything outside the standard. The MRZ carries
    # codes that are not countries at all — stateless, refugee, United Nations —
    # and inventing an issuing country for one of those is worse than leaving the
    # field for a person to fill in.
    #
    # @param code [#to_s] alpha-3 code, any case
    # @return [String, nil] the alpha-2 code, or nil outside ISO 3166-1
    def self.from_alpha3(code) = ALPHA3[code.to_s.upcase]
  end
end
