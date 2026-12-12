global.player_has_moved = false;

global.dialogue_data = [
    { 
        name: "???",  
        portrait: spr_tutorial_ghost, 
        text: "Hey, seems like you're lost..." },
    { 
        name: "???",  
        portrait: spr_tutorial_ghost, 
        text: "Well, let me introduce myself." },
    { 
        name: "Ghost", 
        portrait: spr_tutorial_ghost, 
        text: "I'm Ghost, yes, it's a very creative name." },
    {
        name: "Ghost",
        portrait: spr_tutorial_ghost,
        text: "It seems like you already know how to move, wowie.",
        condition: function() { return global.player_has_moved; }
    },
    {
        name: "Ghost",
        portrait: spr_tutorial_ghost,
        text: "You can move using the keyboard arrows or by using the WASD keys.",
        condition: function() { return !global.player_has_moved; }
    }
    
];