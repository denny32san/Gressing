/// obj_dialogue - Step Event

blink_timer++;


// ============================================
// OPENING ANIMATION
// ============================================

open_amount = min(1, open_amount + 0.12);


// ============================================
// TYPEWRITER
// ============================================

if (open_amount >= 1
&& text_position < string_length(current_text))
{
    text_position = min(
        string_length(current_text),
        text_position + text_speed
    );
}


// ============================================
// ENTER / SPACE SUPPORT
// ============================================

if (keyboard_check_pressed(vk_enter)
|| keyboard_check_pressed(vk_space))
{
    advance_dialogue();
}