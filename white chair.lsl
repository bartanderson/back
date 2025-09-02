// Simplified Chair Script for Black Team

// GLOBALS
string g_SitText = "Laze";   // Text to replace "sit" in the pie menu
vector g_SitOffset = <0.72, 0.0, -0.15>;  // Sit offset
key g_LastAvatar = NULL_KEY; // Stores the last avatar to sit on the object

// EVENTS
default 
{
    state_entry() 
    {
        // Set up the sit text and sit target offset
        llSetSitText(g_SitText);
        llSitTarget(g_SitOffset, llEuler2Rot(<PI, PI_BY_TWO, 0>));
    }

    changed(integer change) 
    {
        key id = llAvatarOnSitTarget();
        if (change & CHANGED_LINK) 
        {
            if (id != NULL_KEY && g_LastAvatar == NULL_KEY) 
            {
                // An avatar sat on the object
                g_LastAvatar = id;
                llMessageLinked(LINK_SET, 0, "white", id);// Notify other scripts    
            }
            
            if (id == NULL_KEY && g_LastAvatar != NULL_KEY) 
            {
                // Avatar is getting off the object
                g_LastAvatar = NULL_KEY;
                llMessageLinked(LINK_SET, 0, "white_left", id); // Notify other scripts
            }
        }
    }
}