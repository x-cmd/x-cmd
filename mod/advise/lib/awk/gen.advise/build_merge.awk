BEGIN{
    IS_YML_DATA = true;
    Q2_1 = SUBSEP "\"1\""
    Q2_CASE = "\"#case\""
    Q2_TLDR = "\"#tldr\""
    arr_cut( FILTER_FIELD, ENVIRON[ "X_CMD_ADVISE_FILTER_FIELD" ], "\n" )
    Q2_EN = "\"en\""
    Q2_ZH = "\"zh\""
    # LANG_FILTER: comma-separated language codes to keep (e.g. "en", "en,zh"),
    # or "all"/empty to keep every language
    # Known language codes: only keys in this set are treated as languages
    # when filtering, so two-letter non-language keys (e.g. "on", "go") survive
    arr_cut( _langs_all, "en,zh,de,es,fr,it,pt-br,pt-pt,ru,uk,ja,ko,cs,pl,ro,tr,vi,th,id", "," )
    for (_i in _langs_all)  LANG_ALL_SET[ "\"" _langs_all[_i] "\"" ] = 1

    LANG_FILTER = ENVIRON[ "X_CMD_ADVISE_LANG_FILTER" ]
    if ((LANG_FILTER != "") && (LANG_FILTER != "all")) {
        arr_cut( _langs, LANG_FILTER, "," )
        for (_i in _langs)  LANGS_SET[ "\"" _langs[_i] "\"" ] = 1
        LANG_FILTER_ON = 1
    }
}

{
    if (IS_YML_DATA == true) parse_yml_data_after_tokenize(obj, $0)
    else parse_jsons_after_tokenize(o, $0)
}

## Section: "<useparam>" --> "#useparam"
function parse_yml_data_after_tokenize( obj, text,       _arr, _arrl, i, j, item, v){
    _arrl = json_split2tokenarr( _arr, text )
    for (i=1; i<=_arrl; ++i) {
        item = _arr[i]
        if ( ( item ~ "^\"") && ( JITER_LAST_KP == "") && ( JITER_STATE == "{")) {
            if ((item ~ /^"<[^<>]+>"$/) && (JITER_FA_KEYPATH !~ "\"#synopsis\"")) {
                v = juq(item)
                if (v == "<ref>") item = "\"$ref\""
                else item = jqu( "#" substr(v, 2, length(v)-2) )
            }
        }
        jiparse( obj, item )
    }
    if ( JITER_LEVEL != 0 ) return
    JITER_CURLEN = 0
    IS_YML_DATA = false
}

function parse_jsons_after_tokenize( o, text,       _ ){
    if ( text == X_CMD_ADVISE_ERREXIT ) exit(1)
    jiparse_after_tokenize(_, text)
    if ( JITER_LEVEL != 0 ) return
    jmerge_soft(o, _)
    delete _ ;  JITER_CURLEN = 0
}

# EndSection

## Section: parse special fields
function parse_special_fields_value( o, kp,       v ){
    v = o[ kp ]
    if ( v == "{" )         parse_special_fields_dict( o, kp )
    else if ( v == "[" )    parse_special_fields_list( o, kp )
    return
}

function parse_special_fields_dict( o, kp,        i, l, key ){
    l = o[ kp L ]
    for (i=1; i<=l; ++i){
        key = o[ kp, i ]
        if (Q2_CASE == key) parse_case_gpae_tldr_data(o, kp, key)
        else parse_special_fields_value(o, kp SUBSEP key)
    }

    l = FILTER_FIELD[ L ]
    for (i=1; i<=l; ++i) jdict_rm(o, kp, "\"#"FILTER_FIELD[i]"\"")

    # Keep only the languages in LANGS_SET (e.g. "en,zh") when the lang
    # filter is on
    # Only filter dicts containing 'en' or 'zh' (localized dict), to avoid removing
    # normal keys like subcmd 'ls'/'rm' or cand 'on'/'off'
    if ((LANG_FILTER_ON == 1) && (jdict_has(o, kp, Q2_EN) || jdict_has(o, kp, Q2_ZH))) {
        l = o[ kp L ]
        for (i=l; i>=1; --i){
            key = o[ kp, i ]
            if (key in LANGS_SET)  continue
            if (key in LANG_ALL_SET)    jdict_rm(o, kp, key)
        }
    }
}

function parse_special_fields_list(o, kp,        i, l){
    l = o[ kp L ]
    for (i=1; i<=l; ++i) parse_special_fields_value(o, kp SUBSEP "\""i"\"")
}

function parse_case_gpae_tldr_data( o, kp, key,     i, l, _kp, _kp_tldr ){
    l = o[ kp, key L ]
    for (i=1; i<=l; ++i){
        _kp = kp SUBSEP key SUBSEP "\""i"\""
        if (o[ _kp, "\"tldr\"" ] == "true"){
            if ( ! jdict_has(o, kp, Q2_TLDR) ) jdict_put(o, kp, Q2_TLDR, "[")
            jlist_put(o, kp SUBSEP Q2_TLDR, "{")
            _kp_tldr = kp SUBSEP Q2_TLDR SUBSEP "\""o[ kp, Q2_TLDR L ]"\""
            jdict_put(o, _kp_tldr, "\"cmd\"", o[ _kp, "\"act\""])
            # cp(o, _kp_tldr, o, _kp SUBSEP "\"goal\"")
            jmerge_soft___value( o, _kp_tldr, o, _kp SUBSEP "\"goal\"" )
        }
    }
}

# EndSection

END{
    if (o[L] > 0) {
        jmerge_soft(o, obj)
        parse_special_fields_value(o, Q2_1)
        print jstr0(o, Q2_1)
        exit(0)
    }
    parse_special_fields_value(obj, Q2_1)
    print jstr0(obj, Q2_1)
}
