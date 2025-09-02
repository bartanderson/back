integer GetLinkNumber(string linkName) // linkName -> linkNumber
{
    integer x;
    integer numprims = llGetNumberOfPrims();
    for (x=1;x <= numprims;x++)
    {
        if(linkName == llGetLinkName(x))
        {
            return x;
        }
    }
    return 0; //returning 0 means an error: name not found
}
ResetSeatedPlayers()
{
    integer i;
    for(i=1;i<= llGetNumberOfPrims();i++)
    {
        if(llGetAgentSize(llGetLinkKey(i)) != ZERO_VECTOR)
        {
            vector main = llList2Vector(llGetLinkPrimitiveParams(GetLinkNumber("Backgammon"),[PRIM_POSITION]),0);
        
            vector someplayer = llList2Vector(llGetLinkPrimitiveParams(i,[PRIM_POSITION]),0);
            integer p;
        
            if(someplayer.y - main.y > .5)
            {
                //llSay(0,llKey2Name(llGetLinkKey(i)) + " white");
                //white = llGetLinkKey(i);
                llMessageLinked(LINK_THIS, 0, "white", llGetLinkKey(i));
            }
            else if(someplayer.y - main.y < -.5)
            {
                //llSay(0,llKey2Name(llGetLinkKey(i)) + " black");
                //black= llGetLinkKey(i);
                llMessageLinked(LINK_THIS, 0, "black", llGetLinkKey(i));
            }
        }
    }
}

setUpDie(string name)
{
    integer n = GetLinkNumber(name);
    string tex;
    string wtex = "2c044d5a-0d84-4104-8877-626404c97e71";
    string btex = "e798a047-17da-74ef-953e-a760ffe0d74d";
    if(llGetSubString(name,0,0) == "b") tex = btex;
    if(llGetSubString(name,0,0) == "w") tex = wtex;
    llSetLinkPrimitiveParamsFast(n,[PRIM_TEXTURE,0,tex,<.15,.9,0>,<.585,.01,0>,0]); //1
    llSetLinkPrimitiveParamsFast(n,[PRIM_TEXTURE,1,tex,<.15,.9,0>,<.745,.01,0>,0]); //2
    llSetLinkPrimitiveParamsFast(n,[PRIM_TEXTURE,2,tex,<.15,.9,0>,<.915,.01,0>,0]); //3
    llSetLinkPrimitiveParamsFast(n,[PRIM_TEXTURE,4,tex,<.15,.9,0>,<.080,.01,0>,0]); //4
    llSetLinkPrimitiveParamsFast(n,[PRIM_TEXTURE,3,tex,<.15,.9,0>,<.245,.01,0>,0]); //5
    llSetLinkPrimitiveParamsFast(n,[PRIM_TEXTURE,5,tex,<.15,.8,0>,<.412,.01,0>,0]); //6
}
default
{
    state_entry()
    {
        setUpDie("wdie1");
        setUpDie("wdie2");
        setUpDie("bdie1");
        setUpDie("bdie2");
    }

    touch_start(integer total_number)
    {

    }
    
    link_message(integer sender_num, integer num, string str, key id)
    {
        if(str == "ResetSeatedPlayers")
        {
            ResetSeatedPlayers();
        }
    }
}
