// Test Tools: writes the results of the tests, and turns values into text.
//
// nengine_store_set and nengine_store_save are Kronos's storage functions. They write
// cod25/kronos/test_tools/<file name>.json. A line of ours is stored under a key: l000, l001, ...
// The key "count" says how many lines belong to the last match: older ones can linger above them.

#namespace tt_log;

function start()
{
    level.tt_log_store = "test_tools";    // the folder in cod25/kronos/
}

function save_lines( lines, file_name )
{
    nengine_store_set( level.tt_log_store, "count", lines.size );
    for ( line_number = 0; line_number < lines.size; line_number++ )
    {
        nengine_store_set( level.tt_log_store, line_key( line_number ), lines[ line_number ] );
    }
    nengine_store_save( level.tt_log_store, file_name );
}

// 7 -> "l007", so the lines stay in order.
function line_key( line_number )
{
    if ( line_number < 10 )
    {
        return "l00" + line_number;
    }
    if ( line_number < 100 )
    {
        return "l0" + line_number;
    }
    return "l" + line_number;
}

// Any value -> text for a line.
function to_text( value )
{
    if ( !isdefined( value ) )
    {
        return "undefined";
    }
    return "" + value;
}
