string tex = "17db371d-9413-3f10-c247-a4dc10a78e69";
default
{
    state_entry()
    {
        llSay(0, "Hello, Avatar!");
    }

    touch_start(integer total_number)
    {
        //llOwnerSay((string)llDetectedTouchFace(0));
        //llOwnerSay((string)llGetTexture(2));
        llSetPrimitiveParams([PRIM_TEXTURE,0,tex,<.23,.23,0>,<.385,-.195,0>,PI_BY_TWO]); //1
        llSetPrimitiveParams([PRIM_TEXTURE,1,tex,<.23,.23,0>,<.325,-.13,0>,PI_BY_TWO]); //2
        llSetPrimitiveParams([PRIM_TEXTURE,2,tex,<.23,.23,0>,<.330,.125,0>,PI_BY_TWO]); //3
        llSetPrimitiveParams([PRIM_TEXTURE,4,tex,<.23,.23,0>,<.33,-.62,0>,PI_BY_TWO]); //4
        llSetPrimitiveParams([PRIM_TEXTURE,3,tex,<.23,.23,0>,<1.0,-.62,0>,PI_BY_TWO]); //5
        llSetPrimitiveParams([PRIM_TEXTURE,5,tex,<.23,.23,0>,<.675,-.62,0>,PI_BY_TWO]); //6
    }
}
 