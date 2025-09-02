// Centralized Player Management Script

// GLOBALS
key g_WhitePlayer = NULL_KEY; // Key of the seated white player
key g_BlackPlayer = NULL_KEY; // Key of the seated black player

// EVENTS
default
{
    state_entry()
    {
        // Initialize the script
        llSay(0, "Player Management Script Initialized.");
    }

    link_message(integer sender_num, integer num, string str, key id)
    {
        // Handle messages from the chair scripts
        if (str == "white")
        {
            // A player sat on the white chair
            g_WhitePlayer = id;
            llSay(0, "White player seated: " + llKey2Name(id));
            // Notify the game logic (e.g., main script)
            llMessageLinked(LINK_SET, 0, "white_seated", id);
        }
        else if (str == "black")
        {
            // A player sat on the black chair
            g_BlackPlayer = id;
            llSay(0, "Black player seated: " + llKey2Name(id));
            // Notify the game logic (e.g., main script)
            llMessageLinked(LINK_SET, 0, "black_seated", id);
        }
        else if (str == "white_left")
        {
            // The white player left the chair
            g_WhitePlayer = NULL_KEY;
            llSay(0, "White player left.");
            // Notify the game logic (e.g., main script)
            llMessageLinked(LINK_SET, 0, "white_left", NULL_KEY);
        }
        else if (str == "black_left")
        {
            // The black player left the chair
            g_BlackPlayer = NULL_KEY;
            llSay(0, "Black player left.");
            // Notify the game logic (e.g., main script)
            llMessageLinked(LINK_SET, 0, "black_left", NULL_KEY);
        }
    }
}