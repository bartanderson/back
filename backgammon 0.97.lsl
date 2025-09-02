// need to break this up into multiple scripts so that I don't get stack heap collisions
key white = NULL_KEY;
key black = NULL_KEY;
string turn = "";
string suave_top_key = "41235820-8509-e45b-7151-d70d08d7e81c";
string suave_sides = "fd42d348-f333-cd5f-2f8f-22ddbda12542";
integer INSIDE = 0;
integer OUTSIDE = 1;
float checkerheight;
float localHeight;
integer whiteOnce;
integer blackOnce;
integer d1; // value rolled by die one
integer d2; // value rolled by die two
integer u1; // copy of d1
integer u2; // copy of d2

//    .991          .553   .445         .006 
// b12 a              b      e            f .07 b1/w24
//
//     --------------------------------------- .40
//
//
//     --------------------------------------- .60
//
//
// w12 c              c      g            h .92 w1/b24

//white1 - white24 are equivalent to
//black24 - black1
// white and black designations are synonyms where w1 = b24, w2 = b23, w3 = b22 ... w24 = b1 

float left2 = .978;
float right2 = .548;
float left1 = .445;
float right1 = .014;

float topWhite = .030;
float bottomWhite = .395;
float topBlack = .611;
float bottomBlack = .975;

list xList; // 0-11
list bList; // 0-5
list wList; // 0-5

list BoardList; //white1 is 0 black1 is 23 -- 
list OffBoardList;
list BarList;
ResetSeatedPlayers(){
    llMessageLinked(LINK_THIS,0 , "ResetSeatedPlayers", NULL_KEY);
}

integer isWhite(string name)
{
    if( llGetSubString(name,0,0) != "w")
    {
       return FALSE;
    }
    return TRUE;
}

integer isBlack(string name)
{
    if( llGetSubString(name,0,0) != "b")
    {
       return FALSE;
    }
    return TRUE;
}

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

float MIN(float x, float y)
{
    if(x < y)
     return x;
    else
     return y;
}
float MAX(float x, float y)
{
    if(x > y)
     return x;
    else
     return y;
}

vector UVFromWorld(vector World)
{
    vector s = llGetScale();
    vector s2 = s;
    s2.x /= 2; s2.y /= 2;
    vector p = llGetPos();
    
    vector r = (s2-(p-World)/llGetRot()); // not rotated
    r.x /= s.x; r.y /= s.y; // scale
    r.z = 0.0; // cause its not used.. zero it
    //calculated from touchpos to be like image location
    return r;
}

vector ScaledFromUV(vector UV)
{
    vector scale = llGetScale();
    UV.x *= scale.x;
    UV.y *= scale.y;
    UV.y -= scale.y/2;
    UV.x -= scale.x/2;
    return UV;
}

float surfaceHeight()
{
    vector p = llGetPos();
    vector v = llGetScale();
    return p.z + v.z/2;
}

float local_surfaceHeight()
{
    vector v = llGetScale();
    return v.z/2;
}

// this initializes the board, populated from the perspective of white and black (white 0, black 1)
init_board()
{
    OffBoardList = [];
    BoardList = [];
    integer i;
    for(i=0;i<24;i++)
    {
        BoardList += "";
    }
    // black and white  
    AddStone("w1",0,1); AddStone("w2",0,1); // 2 stones on 1
    AddStone("w3",0,12); AddStone("w4",0,12); AddStone("w5",0,12); AddStone("w6",0,12); AddStone("w7",0,12); // 5 stones on 12 
    AddStone("w8",0,17); AddStone("w9",0,17); AddStone("w10",0,17); // 3 stones on 17 
    AddStone("w11",0,19); AddStone("w12",0,19); AddStone("w13",0,19); AddStone("w14",0,19); AddStone("w15",0,19);
    
    AddStone("b1",1,1); AddStone("b2",1,1);
    AddStone("b3",1,12); AddStone("b4",1,12); AddStone("b5",1,12); AddStone("b6",1,12); AddStone("b7",1,12);
    AddStone("b8",1,17); AddStone("b9",1,17); AddStone("b10",1,17);
    AddStone("b11",1,19); AddStone("b12",1,19); AddStone("b13",1,19); AddStone("b14",1,19); AddStone("b15",1,19); // 5 stones on 19
}

string RemoveStone(integer color, integer position)
{
    //0 black
    //1 white
    //position is 1-24
    if(color == 1)
    {
        position = 24 - position;
    }
    else
    {
        position -= 1;
    }
    string points = llList2String(BoardList,position);
    list t = llParseString2List(points,[","],[]);
    integer len = llGetListLength(t);
    string name = llList2String(t,len-1);
    string replacement;
    if(len > 1)
    {
        t = llListReplaceList(t,[],len-1,len-1);
        replacement = llDumpList2String(t,",");
    }
    else
    {
        replacement = "";
    }
    BoardList = llListReplaceList(BoardList,[replacement],position,position);
    return name;
}

AddStone(string name, integer color, integer position)
{
    //0 black
    //1 white
    //position is 1-24
    if(color == 1)
    {
        position = 24 - position;
    }
    else
    {
        position -= 1;
    }
    string point = llList2String(BoardList,position);
    if(llStringLength(point)>0)
    {
        point += ",";
    }
    point += name;
    BoardList = llListReplaceList(BoardList,[point],position,position);
}

Arrange(integer color, integer position)
{
    // Responsible for arranging the pieces on the board based on the provided color and position.
    // It handles orientation, stacking, and positioning of pieces
    string debug = "debug " + (string)color + " " + (string)position + " ";
    //0 black
    //1 white
    //position is 0-23
    integer xListPos;
    if(position>11)
    {
        xListPos = 23 - position; // 12-23 -> 11-0
    }
    else
    {
        xListPos = position; // 0-11 -> 0-11 
    } 
    if(color == 1)  // blacks positions in BoardList is 0-23 for white we convert by subtracting from 23 to get 23-0
    {
        position = 23 - position; //0-23 -> 23-0
    }

    debug += (string) xListPos + " " + (string)position;
    //llOwnerSay(debug); return;
    string points = llList2String(BoardList,position);
    list t = llParseString2List(points,[","],[]);
    integer len = llGetListLength(t);
    if(len <1) return;
    float height = localHeight;
    integer x;
    //llOwnerSay(" string " + llList2String(t,0));
    string colorname = llGetSubString(llList2String(t,0),0,0);
    list eitherList;
    if(position >11)
    {
        eitherList = bList;
    }
    else
    {
        eitherList = wList;
    }

    integer index;
    for(x=0;x<len;x++)
    {
        if(position >11)
        {
            index = x%5;
        }
        else
        {
            index = 4 - (x%5);
        }
        if(x+1 > 10) // this is for stacking
        {
            height = localHeight + 2 * checkerheight;
        }
        else if(x+1 > 5) // not stacked
        {
            height = localHeight + checkerheight;
        }
        else
        {
            height = localHeight;
        }
        llSetLinkPrimitiveParamsFast(
            GetLinkNumber(llList2String(t,x)),
            [PRIM_POSITION,ScaledFromUV(<llList2Float(xList,xListPos),llList2Float(eitherList,index),height>)]
        );
    }
}
    
positionSilver1(integer color, integer position)
{
    sharedposition(1, color, position);

}
positionSilver2(integer color, integer position)
{
    sharedposition(2, color, position);

}
positionGold(integer color, integer position)
{
    sharedposition(0, color, position);
}

sharedposition(integer gs, integer color, integer position)
{
    // this uses the gs parameter to determine what to move (gold, silver1 or silver2)
    // the color parameter decides whether the position is relative to white or blacks position (symmetrical)
    // position is the numerical position 0 through 23 relative to white or black, where 0 is the beginning and 23 the last one prior to bearoff position
    // gs
    // 0 gold
    // 1 silver1
    // 2 silver2
    // color
    //0 black
    //1 white
    //position is 0-23
    integer extra; // for bearing off and bar ??
    
    if(position == 24)
    {
        extra = 24;
        position = 23;
    }
    if(position == 25)
    {
        extra = 25;
        position = 17;
    }
    integer xListPos;
    if(position>11)
    {
        xListPos = 23 - position; // 12-23 -> 11-0
    }
    else
    {
        xListPos = position; // 0-11 -> 0-11 
    } 
    if(color == 1)
    {
        position = 23 - position; //0-23 -> 23-0
    }   
    list eitherList;
    if(position >11)
    {
        eitherList = bList;
    }
    else
    {
        eitherList = wList;
    }
    integer num;
    if(gs == 0) // move appropriate piece as noted at the beginning based on gs value
    {
        num =GetLinkNumber("gold");
    }
    else if(gs == 1) // move appropriate piece as noted at the beginning based on gs value
    {
        num =GetLinkNumber("silver1");
    }
    else if(gs == 2) // move appropriate piece as noted at the beginning based on gs value
    {
        num =GetLinkNumber("silver2");
    }
    if(extra == 24)
    {
        // I think this is for bearing off
        float x1 = llList2Float(xList,xListPos);
        float x2 = llList2Float(xList,xListPos+1);
        float x3 = x1 + 2*(x1-x2);
        llSetLinkPrimitiveParamsFast(
        num,
        [PRIM_POSITION,ScaledFromUV(<x3,llList2Float(eitherList,2),localHeight>)]
        );
    }
    else if(extra == 25)
    {
        // I think this is for the Bar
        float x1 = llList2Float(xList,xListPos);
        float x2 = llList2Float(xList,xListPos-1);
        float x3;
        if(position == 17) // and this is probably to differentiate for colors
        {
            float x3 = x1 + x1-x2;
        }
        else
        {
            float x3 = x1 - x1-x2;
        }
        llSetLinkPrimitiveParamsFast(
        num,
        [PRIM_POSITION,ScaledFromUV(<x3,llList2Float(eitherList,2),localHeight>)]
        );
    }
    else
    {
        llSetLinkPrimitiveParamsFast(
        num,
        [PRIM_POSITION,ScaledFromUV(<llList2Float(xList,xListPos),llList2Float(eitherList,2),localHeight>)]
        );
    }
}


fillLists()
{
    // first 6 xList
    float d = (left1 -right1)/6;
    float d2 = d/2 + right1;
    integer i;
    for(i=0;i<6;i++)
    {
        xList += d2 + (i * d);
    }
    
    // second 6 xList
    d = (left2 - right2)/6;
    d2 = d/2 + right2;
    for(i=0;i<6;i++)
    {
        xList += d2 + (i * d);
    }
    
    //wList
    d = (topWhite - bottomWhite)/5;
    d2 = d/2 + bottomWhite;
    for(i=0;i<5;i++)
    {
        wList += d2 + (i * d);
    }
    
    //bList
    d = (topBlack - bottomBlack)/5;
    d2 = d/2 + bottomBlack;
    for(i=0;i<5;i++)
    {
        bList += d2 + (i * d);
    }
}

integer op; // TODO - need to initialize with chosen player, figure out where that happens relative to move being called
move()
{
//  need to fix to start by setting op to chosen player
    init_board();
    refreshMove();
    op = !op;
}

refreshMove()
{
    integer i;
    for(i=0;i<24;i++)
    {
        Arrange(0,i); 
    }
}

llSay2( string message)
{
    if(white != NULL_KEY)
        llInstantMessage(white, message);
    if(black != NULL_KEY)
        llInstantMessage(black, message);
}

init()
{

    vector s = llGetScale();
    checkerheight = s.x/160;
    fillLists();
    localHeight = local_surfaceHeight() + checkerheight/2;
    llSetTexture(suave_sides,ALL_SIDES);
    llSetTexture(suave_top_key,0);
    init_board();
    refreshMove();
    turn = NULL_KEY;
    whiteOnce = FALSE;
    blackOnce = FALSE;
    halfRollFinish();
    hideAll();
    //positionSilver1(0,24); // trying to get to storage position
    //positionGold(1,24); // trying to get to storage position
    ResetSeatedPlayers();
    llSay2("Reset complete");
}

//Gets the link number of a seated avatar
integer GetAgentLinkNumber(key avatar)
{
    integer linkNum = 1 + llGetNumberOfPrims();
    key linkKey;
    //Next we get the linkKey and make sure it's not null, if it's null we are done.
    while((linkKey = llGetLinkKey( --linkNum )))//is the key valid?
        if(avatar == linkKey)//is it the avatar we want?
            return linkNum;//It's the avatar we want so return.
    //avatar wasn't not found
    //return a number that isn't a LINK_* flag not a valid link number either.
    return 0x7FFFFFFF;//max int.
}//Written by Strife Onizuka

//DIALOG MENU by Kyrah Abattoir with ordered buttons by Bart

integer menu_handler;
integer menu_channel;
menu(key user,string title,list buttons)//make dialog easy, pick a channel by itself and destroy it after 5 seconds
{
    menu_channel = (integer)(llFrand(99999.0) * -1);//yup a different channel at each use
    menu_handler = llListen(menu_channel,"","","");
    list orderedbuttons = llList2List(buttons, -3, -1) + llList2List(buttons, -6, -4)
        + llList2List(buttons, -9, -7) + llList2List(buttons, -12, -10);
    llDialog(user,title,orderedbuttons,menu_channel);
    llSetTimerEvent(5.0);
}
switchTurns()
{
    if(turn == "black")
    {
        turn = "white";
    }
    else if(turn == "white")
    {
        turn = "black";
    }

    if(turn == "")
    {
        halfRollFinish();
    }
}
roll(key avatar)
{
    // blackOnce and whiteOnce are used to determine if the player has rolled or not
    string color;
    if(avatar == black)
    {
        color = "b";
    }
    if(avatar == white)
    {
        color = "w";
    }
    integer x = 1 + (integer)llFrand(13);
    integer y = 1 + (integer)llFrand(13);
    integer z = 1 + (integer)llFrand(13);
    integer x1 = 1 + (integer)llFrand(13);
    integer y1 = 1 + (integer)llFrand(13);
    integer z1 = 1 + (integer)llFrand(13);
    llSetLinkPrimitiveParamsFast(GetLinkNumber(color + "die1"),[PRIM_ROTATION,llEuler2Rot(<PI_BY_TWO * x,PI_BY_TWO * y,PI_BY_TWO * z>)]);
    llSetLinkPrimitiveParamsFast(GetLinkNumber(color + "die2"),[PRIM_ROTATION,llEuler2Rot(<PI_BY_TWO * x1,PI_BY_TWO * y1,PI_BY_TWO * z1>)]);

    if(color == "w")
    {
        d1 = dieValue("wdie1");
        d2 = dieValue("wdie2");
    }
    else
    if(color == "b")
    {
        d1 = dieValue("bdie1");
        d2 = dieValue("bdie2");
    }
    u1 = d1;
    u2 = d2;
}

halfRoll(key avatar)
{
    integer dieLinkNumber;
    // this is where play begins with each player rolling one die and the higher going first with the die rolled
    string color;
    if(avatar == black)
    {
        color = "b";
        if(blackOnce) return;
            blackOnce = TRUE;
    }
    if(avatar == white)
    {
        color = "w";
        if(whiteOnce) return;
            whiteOnce = TRUE;
    }

    vector v1 = llList2Vector(llGetLinkPrimitiveParams(GetLinkNumber(color + "die2"),[PRIM_POSITION]),0);
    vector v2 = llGetPos();
    
    vector v = ScaledFromUV(UVFromWorld(llList2Vector(llGetLinkPrimitiveParams(GetLinkNumber(color + "die2"),[PRIM_POSITION]),0)));
//llOwnerSay((string)(v1.z - v2.z));
    if(color == "w")
    {
        v.x = v.x - .3;
    }
    else
    {
        v.x = v.x + .3;
    }
    v.y = v.y + .15;
    v.z = v1.z - v2.z;
    dieLinkNumber = GetLinkNumber(color + "die1");
    llSetLinkPrimitiveParamsFast(dieLinkNumber,[PRIM_POSITION,v]);
    integer x = 1 + (integer)llFrand(13);
    integer y = 1 + (integer)llFrand(13);
    integer z = 1 + (integer)llFrand(13);
    llSetLinkPrimitiveParamsFast(dieLinkNumber,[PRIM_ROTATION,llEuler2Rot(<PI_BY_TWO * x,PI_BY_TWO * y,PI_BY_TWO * z>)]);
    llOwnerSay((string)ScaledFromUV(UVFromWorld(llList2Vector(llGetLinkPrimitiveParams(GetLinkNumber(color + "die2"),[PRIM_POSITION]),0))));
    if(color == "w")
    {
        d1 = dieValue("wdie1");
        u1 = d1;
    }
    else if(color == "b")
    {
        d2 = dieValue("bdie1");
        u2 = d2;
    }
    if(blackOnce && whiteOnce)
    {
        if(d1 > d2)
        {
            turn = "white";
            llSay2("White to play first using " + (string)d1 + " " + (string)d2);
            myTurn(dieLinkNumber,white,TRUE);
        }
        else if(d2 > d1)
        {
            turn = "black";
            llSay2("Black to play first using " + (string)d1 + " " + (string)d2);
            myTurn(dieLinkNumber,black,TRUE);
        }
        else
        {
            llSay2("Roll again, tied values");
            init();
        }
    }
}

halfRollFinish()
{
    // this restores the dice rolled for white and black to their original positions
    vector v1 = llList2Vector(llGetLinkPrimitiveParams(GetLinkNumber("bdie2"),[PRIM_POSITION]),0);
    vector v2 = llGetPos();
    
    vector vw = ScaledFromUV(UVFromWorld(llList2Vector(llGetLinkPrimitiveParams(GetLinkNumber("wdie2"),[PRIM_POSITION]),0)));
    vector vb = ScaledFromUV(UVFromWorld(llList2Vector(llGetLinkPrimitiveParams(GetLinkNumber("bdie2"),[PRIM_POSITION]),0)));
    vw.y = vw.y + .15;
    vb.y = vb.y + .15;
    vw.z = v1.z - v2.z;
    vb.z = vw.z;
    llSetLinkPrimitiveParamsFast(GetLinkNumber("wdie1"),[PRIM_POSITION,vw]);
    llSetLinkPrimitiveParamsFast(GetLinkNumber("bdie1"),[PRIM_POSITION,vb]);
    hideAll();
}

integer dieValue(string diename)
{
        rotation rot = (rotation)llList2Rot(llGetLinkPrimitiveParams(GetLinkNumber(diename),[PRIM_ROTATION]),0);
        vector vf = llRot2Fwd(rot);
        vector vl = llRot2Left(rot);
        vector vr = llRot2Up(rot);
//        llOwnerSay((string)vf.z + " " +(string)vl.z + " " +(string)vr.z); 
        integer f;
        integer l;
        integer r;
//        llOwnerSay("roll");
        if(vf.z > .5) return 3;
        if(vf.z < -.5) return 4;
        if(vl.z > .5) return 5;
        if(vl.z < -.5) return 2;
        if(vr.z > .5) return 1;
        if(vr.z < -.5) return 6;
        return 0; // this should never happen, but could if passed wrong die name
}

hideAll()
{
    llSetLinkPrimitiveParamsFast(GetLinkNumber("gold"),[PRIM_POSITION,ZERO_VECTOR]);   
    llSetLinkPrimitiveParamsFast(GetLinkNumber("silver1"),[PRIM_POSITION,ZERO_VECTOR]);   
    llSetLinkPrimitiveParamsFast(GetLinkNumber("silver2"),[PRIM_POSITION,ZERO_VECTOR]);   
}
hideSilver1()
{
    llSetLinkPrimitiveParamsFast(GetLinkNumber("silver1"),[PRIM_POSITION,ZERO_VECTOR]);   
}
hideSilver2()
{
    llSetLinkPrimitiveParamsFast(GetLinkNumber("silver2"),[PRIM_POSITION,ZERO_VECTOR]);   
}
hideGold()
{
    llSetLinkPrimitiveParamsFast(GetLinkNumber("gold"),[PRIM_POSITION,ZERO_VECTOR]);   
}
integer UV2BoardList(vector here)
{
    //0 black
    //1 white
    integer i;
    integer color;
    integer position;
    // blacks positions in BoardList is 0-23 for white we convert by subtracting from 23 to get 23-0
    float delta = llFabs(llList2Float(xList,0) - llList2Float(xList,1))/2.2; // less than half the distance
    if(here.y > topWhite && here.y < bottomWhite)
    {
        color = 1;
    }
    else if(here.y > topBlack && here.y < bottomBlack)
    {
        color = 0;
    }
    else return -1;
    
    for(i = 0; i<11; i++)
    {
        if(llFabs(here.x - llList2Float(xList,i) ) < delta)
        {
            position = i;
        }
    }
    if(color == 0)
    {
        return position; // 0-11
    }
    else
    {
        return 23 - position; // 12-23
    }
}
integer name2BoardList(string name)
{
    integer i;
    integer num = llGetListLength(BoardList);
    list contents;
    for(i=0;i<num;i++)
    {
        contents = llParseString2List(llList2String(BoardList,i),[","],[]);
        if(llListFindList(contents,[name])>=0)
        {
            return i;
        }
    }
    return -1;
}
integer isOpponent(integer position)
{
    list pieces = llParseString2List(llList2String(BoardList,position),[","],[]);
    if(llGetListLength(pieces) >0)
    {
        string color = llGetSubString(llList2String(pieces,0),0,0);
        if(color == "b")
        {
            if(turn == white)
            {
                return TRUE;
            }
        }
        if(color == "w")
        {
            if(turn == black)
            {
                return TRUE;
            }
        }
        if(color == "b" || color == "w")
        {
            return FALSE;
        }
        else
        {
            return -1;
        }
    }
    return -1;
}
integer isBeyondEnd(integer position)
{
    if((turn == white && position > 23)||(turn == black && position < 0))
    {
        return TRUE;
    }
    else
    {
        return FALSE;
    }
}
integer isAtEnd(integer position)
{
    if((turn == white && position ==24)||(turn == black && position ==0))
    {
        return TRUE;
    }
    else
    {
        return FALSE;
    }
}
integer isBearingOff(key color)
{
    // if they are on the bar they can't be bearing off
    if((turn == white && llSubStringIndex(llList2CSV(BarList),"w")>-1)||(turn == black && llSubStringIndex(llList2CSV(BarList),"b")>-1))
    {
        return FALSE;
    }
    integer i;
    // check the points outside of the last quadrant and if found not bearing off
    for(i=0;i<17;i++)
    {
        if(turn == black)
        {
            if(llSubStringIndex(llList2String(BoardList,i),"b"))
            {
                return FALSE;
            }
        }
        else
        {
            if(llSubStringIndex(llList2String(BoardList,23-i),"w"))
            {
                return FALSE;
            }
        }
    }
    return TRUE;
}

myTurn(integer linkNumber, key linkKey, integer isHalfRoll)
{
    // if isHalfRoll is true then we reuse the values d1 d2 or u1 u2 and use finishHalfRoll when done
    // this logic needs to be called for taking turn after first roll somehow when white and black die are used for first roll
    if(linkKey != black && linkKey != white)
    {
        // ignore
        return;
    }
    string dbgmsg;
    string dieColor;
    key onceColorKey;
    string TFOnce;
    if(linkKey == black)
    {
        dieColor = "black";
    }
    else
    {
       dieColor = "white";
    }
    if(turn == white)
    {
        onceColorKey = white;
        if (whiteOnce)
            TFOnce = "true";
        else
            TFOnce = "false";
    }
    else if (turn == black)
    {
        onceColorKey = black;
        if (blackOnce)
            TFOnce = "true";
        else
            TFOnce = "false";
    }

    if(turn != "white" && turn != "black")
    {
        // halfroll for this avatar
        llSay2("halfRoll " + dieColor);
        halfRoll(onceColorKey);
    }
    else
    {
        
        llSay2("turn = " + dieColor);
        if(TFOnce == "true" && !isHalfRoll)// && isHalfRoll
        {
            roll(turn);
        }
        // otherwise no need to roll, use d1/d2
        //finish with code from on desktop using diff to find similarities

        // move gold to this position from links location
        string linkName = llGetLinkName(linkNumber);
        integer x = name2BoardList(linkName);

        if(isBearingOff(turn))
        {
            if((isAtEnd(x+d1))||(!isBeyondEnd(x+d1) && !isOpponent(x+d1)))
            {
                positionSilver1(0,x+d1);
            }
            if(d1 != d2)
            {
                if((isAtEnd(x+d2))||(!isBeyondEnd(x+d2) && !isOpponent(x+d2)))
                {
                    positionSilver2(0,x+d2);
                }
            }
        }
        else
        {
            if(!isBeyondEnd(x+d1) && !isOpponent(x+d1))
            {
                positionSilver1(0,x+d1);
            }
            if(d1 != d2)
            {
                if(!isBeyondEnd(x+d2) && !isOpponent(x+d2))
                {
                    positionSilver2(0,x+d2);
                }
            }
        }
        
        // put some code here to determine winner (no pieces of that color on board)
    }    
}

default
{
    state_entry()
    {
        init();
    }

    touch_start(integer total_number)
    {
        integer detLinkNumber = llDetectedLinkNumber(0);
        key detLinkKey = llDetectedKey(0);
        if(detLinkKey != black && detLinkKey != white)
        {
            return; // only a seated player is allowed
        }
        if(GetLinkNumber("RESET") == detLinkNumber)
        {
            menu(detLinkKey,"Reset?",["yes","no"]);
            return;
        }
        if(turn == NULL_KEY)
        {
            return;
        }
        myTurn(detLinkNumber, detLinkKey, FALSE); // not a halfRoll yet, but might turn into one
    }
    
    listen(integer channel,string name,key id,string message)
    {
        if (channel == menu_channel) //in case you have others listeners
        {
            if(message == "yes")
            {
                init();
            }
            else if(message == "no")
            {
            }
            llSetTimerEvent(0.0);
            llListenRemove(menu_handler);
        }
    }
    
    timer() //the menu timedout and close its listener
    {
        llSetTimerEvent(0.0);
        llListenRemove(menu_handler);
        llSay2("Listener timed out.");
    }
    
    link_message(integer sender_num, integer num, string str, key id)
    {
        if(str == "white")
        {
            llSay2(llKey2Name(id) + " is playing white.");
            white = id;
        }
        if(str == "black")
        {
            llSay2(llKey2Name(id) + " is playing black.");
            black = id;
        }
        // Handle messages from the player management script
        if (str == "white_seated")
        {
            // A player sat on the white chair
            white = id;
            llSay(0, "White player seated: " + llKey2Name(id));
        }
        else if (str == "black_seated")
        {
            // A player sat on the black chair
            black = id;
            llSay(0, "Black player seated: " + llKey2Name(id));
        }
        else if (str == "white_left")
        {
            // The white player left the chair
            white = NULL_KEY;
            llSay(0, "White player left.");
        }
        else if (str == "black_left")
        {
            // The black player left the chair
            black = NULL_KEY;
            llSay(0, "Black player left.");
        }
    }
    
    changed(integer change)
    {
        key av = llGetLinkKey(llGetNumberOfPrims());
        if(av == llGetOwnerKey(av)) // avatar sitting
        {
            return;
        }
        if(GetAgentLinkNumber(white) != GetLinkNumber("white"))
        {
            if(white != NULL_KEY)
            {
                llSay2("white left the game");
                white = NULL_KEY;
            }
        }
        if(GetAgentLinkNumber(black) != GetLinkNumber("black"))
        {
            if(black != NULL_KEY)
            {
                llSay2("black left the game");
                black = NULL_KEY;
            }
        }
    }
}