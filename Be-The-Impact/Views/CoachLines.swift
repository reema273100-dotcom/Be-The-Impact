import Foundation

/// The coach's words, short and one action at a time.
///
/// Shaden's coach decides *when* to talk and *what is wrong* (in English, from her
/// checks). This file turns each of her lines into one or two short lines from a small
/// set, in everyday Saudi Arabic or plain English. Each line has an id; a recording
/// named `ar_<id>.m4a` or `.mp3` (or `en_<id>`) in "Coach Audio" replaces the iPhone voice
/// for that line, so the coach can be one human voice throughout.
enum CoachLines {
    struct Line {
        let ar: String
        let en: String
    }

    // MARK: - The whole set (numbered in the order the moves use them)
    static let all: [(id: String, line: Line)] = [
        // Getting ready
        ("step_back", Line(ar: "ارجع ورا شوي لين يبان جسمك كله", en: "Step back so I can see all of you")),
        ("feet", Line(ar: "ارجع شوي، رجولك ما تبان", en: "Step back, I can't see your feet")),
        ("yoi", Line(ar: "خلّك واقف معتدل، وطالع الكاميرا", en: "Stand straight and face the camera")),
        ("restart", Line(ar: "نبدأ من جديد", en: "Let's start over")),
        // Move names, said once at the start
        ("name_gedan", Line(ar: "غيدان باراي", en: "Gedan-barai")),
        ("name_oizuki", Line(ar: "أوي زوكي", en: "Oi-zuki")),
        ("name_ageuke", Line(ar: "آغي أوكي", en: "Age-uke")),
        // Turning and stepping
        ("turn_left", Line(ar: "لف جسمك يسار", en: "Turn your body to the left")),
        ("look_left", Line(ar: "طالع يسار", en: "Look to the left")),
        ("look_right", Line(ar: "طالع يمين", en: "Look to the right")),
        ("step_left", Line(ar: "قدّم رجلك اليسار", en: "Step your left foot forward")),
        ("step_right", Line(ar: "قدّم رجلك اليمين", en: "Step your right foot forward")),
        ("turn_around_right", Line(ar: "لف لورا من جهة اليمين", en: "Turn all the way around to your right")),
        ("turn_front_left", Line(ar: "لف يسار لين تطالع قدام", en: "Turn left until you face the front")),
        // Legs
        ("bend_left_knee", Line(ar: "اثني ركبتك اليسار", en: "Bend your left knee")),
        ("bend_right_knee", Line(ar: "اثني ركبتك اليمين", en: "Bend your right knee")),
        ("too_low", Line(ar: "نزلت واجد، ارفع نفسك شوي", en: "Too low, come up a little")),
        ("straight_right_leg", Line(ar: "افرد رجلك اليمين ورا", en: "Straighten your right leg behind you")),
        ("straight_left_leg", Line(ar: "افرد رجلك اليسار ورا", en: "Straighten your left leg behind you")),
        ("back_straight", Line(ar: "خل ظهرك مستقيم", en: "Keep your back straight")),
        // Arms
        ("now_hands", Line(ar: "الحين يدينك", en: "Now your hands")),
        ("left_arm_down", Line(ar: "نزّل يدك اليسار قدامك لتحت", en: "Sweep your left arm down in front of you")),
        ("right_arm_down", Line(ar: "نزّل يدك اليمين قدامك لتحت", en: "Sweep your right arm down in front of you")),
        ("right_fist_hip", Line(ar: "رجّع قبضتك اليمين على خصرك", en: "Pull your right fist to your hip")),
        ("left_fist_hip", Line(ar: "رجّع قبضتك اليسار على خصرك", en: "Pull your left fist to your hip")),
        ("punch_right", Line(ar: "اضرب بيدك اليمين قدام، على مستوى صدرك", en: "Punch forward with your right hand, at chest height")),
        ("punch_left", Line(ar: "اضرب بيدك اليسار قدام، على مستوى صدرك", en: "Punch forward with your left hand, at chest height")),
        ("right_arm_up", Line(ar: "ارفع يدك اليمين فوق جبهتك", en: "Raise your right arm above your forehead")),
        ("left_arm_up", Line(ar: "ارفع يدك اليسار فوق جبهتك", en: "Raise your left arm above your forehead")),
        // Feedback
        ("good_hold", Line(ar: "صح! اثبت", en: "That's right! Hold")),
        ("done", Line(ar: "أحسنت! خلصت الحركة", en: "Well done! You finished the move")),
        ("done_all", Line(ar: "أحسنت! خلصت الحركات كلها", en: "Well done! You finished all the moves")),
        // Framing and moving on (added after testing with blind users)
        ("no_body", Line(ar: "ما أشوفك. خلّ الجوال قايم، وارجع عنه ثلاث خطوات", en: "I can't see you. Stand the phone up and step back three steps")),
        ("head", Line(ar: "ارجع شوي، راسك ما يبان", en: "Step back a little, I can't see your head")),
        ("step_to_right", Line(ar: "خذ خطوة لجهة يمينك", en: "Take a step to your right")),
        ("step_to_left", Line(ar: "خذ خطوة لجهة يسارك", en: "Take a step to your left")),
        ("body_in_view", Line(ar: "ممتاز، أشوفك كامل من راسك لرجولك", en: "Great, I can see all of you, head to toe")),
        ("next_move", Line(ar: "تمام، خلّصت هالحركة. استعد للحركة الجديدة", en: "That move is done. Get ready for the new one")),
        // Detailed coaching (after the second test with blind users)
        ("out_head", Line(ar: "راسك طلع من الكاميرا", en: "Your head is out of the camera")),
        ("out_hands", Line(ar: "يدينك طلعت من الكاميرا", en: "Your hands are out of the camera")),
        ("out_knees", Line(ar: "ركبك طلعت من الكاميرا", en: "Your knees are out of the camera")),
        ("out_feet", Line(ar: "رجولك طلعت من الكاميرا", en: "Your feet are out of the camera")),
        ("out_all", Line(ar: "ما أشوفك، جسمك كله طلع من الكاميرا", en: "I can't see you, your whole body is out of the camera")),
        ("move_1", Line(ar: "نبدأ الحركة الأولى", en: "Starting move one")),
        ("move_2", Line(ar: "الحين الحركة الثانية", en: "Now move two")),
        ("move_3", Line(ar: "الحين الحركة الثالثة", en: "Now move three")),
        ("move_4", Line(ar: "الحين الحركة الرابعة", en: "Now move four")),
        ("move_5", Line(ar: "الحين الحركة الخامسة", en: "Now move five")),
        ("move_6", Line(ar: "الحين الحركة السادسة", en: "Now move six")),
        ("move_7", Line(ar: "الحين الحركة السابعة", en: "Now move seven")),
        ("move_8", Line(ar: "الحين الحركة الثامنة", en: "Now move eight")),
        ("m1_turn", Line(ar: "لف جسمك كله يسار: كتوفك، وخصرك، ورجولك", en: "Turn your whole body left: shoulders, hips and feet")),
        ("m1_step", Line(ar: "وامش خطوة لجهة اليسار برجلك اليسار، مو لقدام الكاميرا", en: "Then step that way with your left foot, not toward the camera")),
        ("shoulders_left", Line(ar: "لف كتوفك يسار أكثر", en: "Turn your shoulders further left")),
        ("hips_left", Line(ar: "لف خصرك يسار أكثر", en: "Turn your hips further left")),
        ("foot_left", Line(ar: "لف رجلك اليسار لين تأشر يسار", en: "Turn your left foot until it points left")),
        ("shoulders_right", Line(ar: "لف كتوفك يمين أكثر", en: "Turn your shoulders further right")),
        ("hips_right", Line(ar: "لف خصرك يمين أكثر", en: "Turn your hips further right")),
        ("foot_right", Line(ar: "لف رجلك اليمين لين تأشر يمين", en: "Turn your right foot until it points right")),
        ("longer_step", Line(ar: "خطوتك قصيرة، وسعها شوي", en: "Your step is short, make it a little longer")),
        ("m2_step", Line(ar: "خلك لاف يسار، وامش خطوة لقدام برجلك اليمين", en: "Stay facing left and step forward with your right foot")),
        ("m3_turn", Line(ar: "حرك رجلك اليمين ولف لورا من جهة اليمين، لين تصير رجلك اليمين قدام", en: "Move your right foot and turn all the way around to the right, until your right foot is in front")),
        ("m4_step", Line(ar: "خلك لاف يمين، وامش خطوة لقدام برجلك اليسار", en: "Stay facing right and step forward with your left foot")),
        ("m5_turn", Line(ar: "حرك رجلك اليسار ولف يسار، لين تطالع الكاميرا ورجلك اليسار قدام", en: "Move your left foot and turn left until you face the camera with your left foot in front")),
        ("face_camera", Line(ar: "لف جسمك لين تطالع الكاميرا", en: "Turn your body until you face the camera")),
        ("m6_step", Line(ar: "امش خطوة لقدام برجلك اليمين، باتجاه الكاميرا", en: "Step forward with your right foot, toward the camera")),
        ("m7_step", Line(ar: "امش خطوة لقدام برجلك اليسار، باتجاه الكاميرا", en: "Step forward with your left foot, toward the camera")),
        ("gedan_left", Line(ar: "سكر يدك اليسار قبضة، وخل ذراعك مستقيمة، ونزلها لين تصير فوق ركبتك اليسار بشوي", en: "Make a fist with your left hand, keep the arm straight, and bring it down to just above your left knee")),
        ("gedan_right", Line(ar: "سكر يدك اليمين قبضة، وخل ذراعك مستقيمة، ونزلها لين تصير فوق ركبتك اليمين بشوي", en: "Make a fist with your right hand, keep the arm straight, and bring it down to just above your right knee")),
        ("arm_straight_left", Line(ar: "افرد ذراعك اليسار", en: "Straighten your left arm")),
        ("arm_straight_right", Line(ar: "افرد ذراعك اليمين", en: "Straighten your right arm")),
        ("fist_lower", Line(ar: "نزل قبضتك شوي، لين تصير فوق ركبتك", en: "Lower your fist a little, to just above your knee")),
        ("fist_higher", Line(ar: "ارفع قبضتك شوي، لين تصير فوق ركبتك", en: "Raise your fist a little, to just above your knee")),
        ("oizuki_right", Line(ar: "سكر يدك اليمين قبضة، واضرب لقدام على مستوى صدرك، وذراعك مستقيمة", en: "Make a fist with your right hand and punch forward at chest height, arm straight")),
        ("oizuki_left", Line(ar: "سكر يدك اليسار قبضة، واضرب لقدام على مستوى صدرك، وذراعك مستقيمة", en: "Make a fist with your left hand and punch forward at chest height, arm straight")),
        ("punch_up", Line(ar: "ارفع قبضتك لين مستوى صدرك", en: "Raise your fist to chest height")),
        ("punch_down", Line(ar: "نزل قبضتك لين مستوى صدرك", en: "Lower your fist to chest height")),
        ("ageuke_right", Line(ar: "سكر يدك اليمين قبضة، وارفع ذراعك فوق جبهتك بشوي، وكوعك مثني", en: "Make a fist with your right hand and raise your arm just above your forehead, elbow bent")),
        ("ageuke_left", Line(ar: "سكر يدك اليسار قبضة، وارفع ذراعك فوق جبهتك بشوي، وكوعك مثني", en: "Make a fist with your left hand and raise your arm just above your forehead, elbow bent")),
        ("arm_higher", Line(ar: "ارفع ذراعك أعلى، فوق جبهتك", en: "Raise your arm higher, above your forehead")),
        ("elbow_more", Line(ar: "اثن كوعك أكثر", en: "Bend your elbow more")),
        ("locked", Line(ar: "عيد الحركة وسوّها صح عشان تنفتح الحركة اللي بعدها", en: "Try this move again and do it correctly to open the next one")),
        // What is wrong
        ("not_facing", Line(ar: "وجهك مو للكاميرا", en: "You are not facing the camera yet")),
        ("knees_bent", Line(ar: "ركبك مثنية، وقف معتدل", en: "Your knees are bent. Stand up straight")),
        ("toward_cam_left", Line(ar: "خطوتك كانت باتجاه الكاميرا، اخطُ على يسارك", en: "You stepped toward the camera. Step to your left instead")),
        ("toward_cam_right", Line(ar: "خطوتك كانت باتجاه الكاميرا، اخطُ على يمينك", en: "You stepped toward the camera. Step to your right instead")),
        ("feet_together", Line(ar: "رجولك للحين جنب بعض، قدّم رجلك اليسار", en: "Your feet are still together. Step out with your left foot")),
        ("right_not_front", Line(ar: "رجلك اليمين للحين مو قدام", en: "Your right foot is not in front yet")),
        ("left_not_front", Line(ar: "رجلك اليسار للحين مو قدام", en: "Your left foot is not in front yet")),
        ("turn_not_enough", Line(ar: "ما لفيت كفاية، كمّل لف يمين", en: "You have not turned far enough. Keep turning right")),
        ("still_sideways", Line(ar: "للحين أنت على جنب، لف أكثر للكاميرا", en: "You are still sideways. Turn more toward the camera")),
        ("punch_short", Line(ar: "لكمتك قصيرة، مدّ قبضتك قدام أكثر", en: "Your punch is too short. Push your fist further forward")),
        ("elbow_less", Line(ar: "كوعك مثني واجد، افتحه شوي", en: "Your elbow is bent too much. Open it a little")),
        // Voice commands
        ("commands", Line(ar: "تقدر تقول: ساعدني، عيد، التالي، أو وقف", en: "You can say: help, repeat, next, or stop")),
        ("not_caught", Line(ar: "ما فهمت عليك. قل ساعدني، عيد، التالي، أو وقف", en: "I didn't catch that. Say help, repeat, next, or stop")),
    ]

    static let byID: [String: Line] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0.line) })

    // MARK: - Shaden's lines → short lines
    /// Which short lines each of the coach's English lines becomes. Left and right are
    /// the user's own left and right, exactly as in her line.
    static let map: [String: [String]] = [
        "You are not facing the camera yet.": ["not_facing"],
        "Your knees are bent. Stand up straight.": ["knees_bent"],
        "You stepped toward the camera. Step to your left instead.": ["toward_cam_left"],
        "You stepped toward the camera. Step to your right instead.": ["toward_cam_right"],
        "Your feet are still together. Step out with your left foot.": ["feet_together"],
        "Your right foot is not in front yet.": ["right_not_front"],
        "Your left foot is not in front yet.": ["left_not_front"],
        "You have not turned far enough. Keep turning right.": ["turn_not_enough"],
        "You are still sideways. Turn more toward the camera.": ["still_sideways"],
        "Your punch is too short. Push your fist further forward.": ["punch_short"],
        "Your elbow is bent too much. Open it a little.": ["elbow_less"],
        // Detailed coaching (second test with blind users)
        "Your head is out of the camera.": ["out_head"],
        "Your hands are out of the camera.": ["out_hands"],
        "Your knees are out of the camera.": ["out_knees"],
        "Your feet are out of the camera.": ["out_feet"],
        "I can't see you, your whole body is out of the camera.": ["out_all"],
        "Starting move one.": ["move_1"],
        "Now move two.": ["move_2"],
        "Now move three.": ["move_3"],
        "Now move four.": ["move_4"],
        "Now move five.": ["move_5"],
        "Now move six.": ["move_6"],
        "Now move seven.": ["move_7"],
        "Now move eight.": ["move_8"],
        "Turn your whole body left: shoulders, hips and feet.": ["m1_turn"],
        "Then step that way with your left foot, not toward the camera.": ["m1_step"],
        "Turn your shoulders further left.": ["shoulders_left"],
        "Turn your hips further left.": ["hips_left"],
        "Turn your left foot until it points left.": ["foot_left"],
        "Turn your shoulders further right.": ["shoulders_right"],
        "Turn your hips further right.": ["hips_right"],
        "Turn your right foot until it points right.": ["foot_right"],
        "Your step is short, make it a little longer.": ["longer_step"],
        "Stay facing left and step forward with your right foot.": ["m2_step"],
        "Move your right foot and turn all the way around to the right, until your right foot is in front.": ["m3_turn"],
        "Stay facing right and step forward with your left foot.": ["m4_step"],
        "Move your left foot and turn left until you face the camera with your left foot in front.": ["m5_turn"],
        "Turn your body until you face the camera.": ["face_camera"],
        "Step forward with your right foot, toward the camera.": ["m6_step"],
        "Step forward with your left foot, toward the camera.": ["m7_step"],
        "Make a fist with your left hand, keep the arm straight, and bring it down to just above your left knee.": ["gedan_left"],
        "Make a fist with your right hand, keep the arm straight, and bring it down to just above your right knee.": ["gedan_right"],
        "Straighten your left arm.": ["arm_straight_left"],
        "Straighten your right arm.": ["arm_straight_right"],
        "Lower your fist a little, to just above your knee.": ["fist_lower"],
        "Raise your fist a little, to just above your knee.": ["fist_higher"],
        "Make a fist with your right hand and punch forward at chest height, arm straight.": ["oizuki_right"],
        "Make a fist with your left hand and punch forward at chest height, arm straight.": ["oizuki_left"],
        "Raise your fist to chest height.": ["punch_up"],
        "Lower your fist to chest height.": ["punch_down"],
        "Make a fist with your right hand and raise your arm just above your forehead, elbow bent.": ["ageuke_right"],
        "Make a fist with your left hand and raise your arm just above your forehead, elbow bent.": ["ageuke_left"],
        "Raise your arm higher, above your forehead.": ["arm_higher"],
        "Bend your elbow more.": ["elbow_more"],
        "Move 1. Turn your whole body left: shoulders, hips and feet. Then step that way with your left foot, not toward the camera.": ["move_1", "m1_turn", "m1_step"],
        "Move 2. Turn your whole body left: shoulders, hips and feet. Stay facing left and step forward with your right foot.": ["move_2", "m1_turn", "m2_step"],
        "Move 2. Stay facing left and step forward with your right foot.": ["move_2", "m2_step"],
        "Move 3. Move your right foot and turn all the way around to the right, until your right foot is in front.": ["move_3", "m3_turn"],
        "Move 4. Turn all the way around to your right. Stay facing right and step forward with your left foot.": ["move_4", "turn_around_right", "m4_step"],
        "Move 4. Stay facing right and step forward with your left foot.": ["move_4", "m4_step"],
        "Move 5. Move your left foot and turn left until you face the camera with your left foot in front.": ["move_5", "m5_turn"],
        "Move 6. Step forward with your right foot, toward the camera. Make a fist with your right hand and raise your arm just above your forehead, elbow bent.": ["move_6", "m6_step", "ageuke_right"],
        "Move 7. Step forward with your left foot, toward the camera. Make a fist with your left hand and raise your arm just above your forehead, elbow bent.": ["move_7", "m7_step", "ageuke_left"],
        "Move 8. Step forward with your right foot, toward the camera. Make a fist with your right hand and raise your arm just above your forehead, elbow bent.": ["move_8", "m6_step", "ageuke_right"],
        "Gedan-barai, left. Make a fist with your left hand, keep the arm straight, and bring it down to just above your left knee. Pull your right fist to your hip.": ["gedan_left", "right_fist_hip"],
        "Gedan-barai, right. Make a fist with your right hand, keep the arm straight, and bring it down to just above your right knee. Pull your left fist to your hip.": ["gedan_right", "left_fist_hip"],
        "Oi-zuki, right. Make a fist with your right hand and punch forward at chest height, arm straight. Pull your left fist to your hip.": ["oizuki_right", "left_fist_hip"],
        "Oi-zuki, left. Make a fist with your left hand and punch forward at chest height, arm straight. Pull your right fist to your hip.": ["oizuki_left", "right_fist_hip"],
        "Bend your left knee and straighten your right leg behind you.": ["bend_left_knee", "straight_right_leg"],
        "Bend your right knee and straighten your left leg behind you.": ["bend_right_knee", "straight_left_leg"],
        "Keep your back straight.": ["back_straight"],
        // Ready / framing
        "I can't see you. Stand the phone up and step back three steps.": ["no_body"],
        "Your head is out of view. Step back a little.": ["head"],
        "Take a step to your right.": ["step_to_right"],
        "Take a step to your left.": ["step_to_left"],
        "I can see all of you now.": ["body_in_view"],
        "That move is done. Get ready for the new one.": ["next_move"],
        "Well done! You finished the move.": ["done"],
        "Turn all the way around to your right.": ["turn_around_right"],
        // Reema's lines while placing the phone, said with Yara's recordings
        "Move a little to your right.": ["step_to_right"],
        "Move a little to your left.": ["step_to_left"],
        "I can see all of you. Get ready.": ["body_in_view"],
        "Face the camera in Yoi and step back until your full body is visible.": ["yoi", "step_back"],
        "Face the camera in Yoi.": ["yoi"],
        "Starting over. Face the camera in Yoi.": ["restart", "yoi"],
        "Step back until your whole body is in view.": ["step_back"],
        "Step back slightly so your feet stay in view.": ["feet"],
        "Stand straight in Yoi facing the camera.": ["yoi"],
        "I see you in Yoi. Hold still.": ["good_hold"],
        // Move 1
        "Move 1. Turn left into Zenkutsu-dachi, left front stance, and prepare your left foot forward.": ["turn_left", "step_left"],
        "Turn your shoulders and hips 90 degrees to your left.": ["turn_left"],
        "Turn your head and face left to look over your left shoulder.": ["look_left"],
        "Step your left foot forward into Zenkutsu-dachi.": ["step_left"],
        "Good left turn and step! Hold right there.": ["good_hold"],
        "Now bend your front left knee forward.": ["bend_left_knee"],
        "Keep your face turned left looking over your front foot.": ["look_left"],
        "Bend your front left knee a bit more.": ["bend_left_knee"],
        "Too deep—come up a little bit.": ["too_low"],
        "Nice front knee bend. Hold.": ["good_hold"],
        "Now straighten your back right leg.": ["straight_right_leg"],
        "Keep your front left knee bent.": ["bend_left_knee"],
        "Straighten your back right leg behind you.": ["straight_right_leg"],
        "Stance looks good! Now set your hands.": ["now_hands"],
        "Gedan-barai! Left downward block. Angle your left arm down at 45 degrees and pull your right hikite to your hip.": ["left_arm_down", "right_fist_hip"],
        "Keep your head and face looking left over your block.": ["look_left"],
        "Keep your back right leg straight.": ["straight_right_leg"],
        "Angle your left arm forward and down at about 45 degrees.": ["left_arm_down"],
        "Pull your right hikite back tight onto your right hip.": ["right_fist_hip"],
        "Strong Gedan-barai! Hold Move 1.": ["good_hold"],
        // Move 2
        "Move 2. Stay facing left and step your right foot forward into Zenkutsu-dachi.": ["look_left", "step_right"],
        "Move 2. Turn to face left and step your right foot forward into Zenkutsu-dachi.": ["look_left", "step_right"],
        "Keep your face turned left as you step your right foot forward.": ["look_left"],
        "Step your right foot forward past your left foot.": ["step_right"],
        "Good right step facing left! Hold.": ["good_hold"],
        "Bend your front right knee and lock your back left leg.": ["bend_right_knee", "straight_left_leg"],
        "Keep looking left over your front right knee.": ["look_left"],
        "Bend your front right knee forward.": ["bend_right_knee"],
        "Too deep—raise your hips slightly.": ["too_low"],
        "Straighten your back left leg behind you.": ["straight_left_leg"],
        "Great Zenkutsu-dachi! Hold.": ["good_hold"],
        "Chudan Oi-zuki! Right lunge punch straight forward at chest height, left hikite to your hip.": ["punch_right", "left_fist_hip"],
        "Keep your face and eyes looking left along your punch.": ["look_left"],
        "Keep your front right knee bent.": ["bend_right_knee"],
        "Keep your back left leg straight.": ["straight_left_leg"],
        "Extend your right Oi-zuki straight forward at chest height.": ["punch_right"],
        "Pull your left hikite back onto your left hip.": ["left_fist_hip"],
        "Keep your chest upright.": ["back_straight"],
        "Strong Oi-zuki! Hold steady.": ["good_hold"],
        // Move 3
        "Move 3. Turn 180 degrees to your right into Zenkutsu-dachi with your right foot forward.": ["turn_around_right", "step_right"],
        "Turn 180 degrees to your right and step your right foot forward.": ["turn_around_right", "step_right"],
        "Good 180-degree right turn! Hold.": ["good_hold"],
        "Gedan-barai! Right downward block. Bend your front right knee and lock your back left leg.": ["right_arm_down", "left_fist_hip"],
        "Angle your right arm forward and down at about 45 degrees.": ["right_arm_down"],
        "Pull your left hikite tight onto your left hip.": ["left_fist_hip"],
        "Strong Move 3 Gedan-barai! Hold.": ["good_hold"],
        // Move 4
        "Move 4. Stay facing right and step your left foot forward into Zenkutsu-dachi.": ["look_right", "step_left"],
        "Move 4. Turn to face right and step your left foot forward into Zenkutsu-dachi.": ["look_right", "step_left"],
        "Keep facing right as you step your left foot forward.": ["look_right"],
        "Step your left foot forward past your right foot.": ["step_left"],
        "Good left step facing right! Hold.": ["good_hold"],
        "Chudan Oi-zuki! Left lunge punch straight forward at chest height, right hikite to your hip.": ["punch_left", "right_fist_hip"],
        "Keep looking right along your left punch.": ["look_right"],
        "Bend your front left knee forward.": ["bend_left_knee"],
        "Too deep—come up slightly.": ["too_low"],
        "Extend your left Oi-zuki straight forward at chest height.": ["punch_left"],
        "Pull your right hikite back onto your right hip.": ["right_fist_hip"],
        "Awesome Move 4 Oi-zuki! Hold steady.": ["good_hold"],
        // Move 5
        "Move 5. Turn 90 degrees left to face forward into Zenkutsu-dachi with your left foot forward.": ["turn_front_left", "step_left"],
        "Turn 90° left to face forward and step your left foot into Zenkutsu-dachi.": ["turn_front_left", "step_left"],
        "Good turn toward the front! Hold.": ["good_hold"],
        "Gedan-barai! Left downward block. Bend your front left knee and lock your back right leg.": ["left_arm_down", "right_fist_hip"],
        "Great Move 5 Gedan-barai! Hold.": ["good_hold"],
        // Moves 6–8
        "Move 6. Step right forward into Zenkutsu-dachi with right Age-uke rising block.": ["step_right", "right_arm_up"],
        "Raise your right forearm above your forehead with your elbow bent around 90 degrees.": ["right_arm_up"],
        "Strong right Age-uke! Hold Move 6.": ["good_hold"],
        "Move 7. Step left forward with left Age-uke rising block.": ["step_left", "left_arm_up"],
        "Raise your left forearm above your forehead with your elbow bent around 90 degrees.": ["left_arm_up"],
        "Pull your right hikite tight onto your right hip.": ["right_fist_hip"],
        "Strong left Age-uke! Hold Move 7.": ["good_hold"],
        "Move 8. Step right forward with right Age-uke rising block.": ["step_right", "right_arm_up"],
        "Awesome Move 8 Age-uke! Hold.": ["good_hold"],
        "Incredible! You completed Moves 1 through 8 of Heian Shodan!": ["done_all"],
        // Full lesson only (the 5-move combo is not reachable from the move buttons)
        "Ready in Yoi! Hold still.": ["good_hold"],
        "Return to Yoi facing the camera to start the 5-move combo.": ["yoi"],
        "Combo Move 1: Turn left into Zenkutsu-dachi, Gedan-barai!": ["turn_left", "step_left", "left_arm_down"],
        "Combo Move 1: Left Zenkutsu-dachi, Gedan-barai angled down.": ["left_arm_down"],
        "Combo Move 2: Step right forward, Chudan Oi-zuki!": ["step_right", "punch_right"],
        "Combo Move 2: Right Zenkutsu-dachi, right Chudan Oi-zuki.": ["punch_right"],
        "Combo Move 3: Turn 180 degrees right, Gedan-barai!": ["turn_around_right", "right_arm_down"],
        "Combo Move 3: Right Zenkutsu-dachi, right Gedan-barai.": ["right_arm_down"],
        "Combo Move 4: Step left forward, Chudan Oi-zuki!": ["step_left", "punch_left"],
        "Combo Move 4: Left Zenkutsu-dachi, left Chudan Oi-zuki.": ["punch_left"],
        "Combo Move 5: Turn 90 degrees left to face forward, Gedan-barai!": ["turn_front_left", "left_arm_down"],
        "Combo Move 5: Face forward, left Zenkutsu-dachi, left Gedan-barai.": ["left_arm_down"],
        "Combo Move 1 locked! Hold.": ["good_hold"],
        "Combo Move 2 locked! Hold.": ["good_hold"],
        "Combo Move 3 locked! Hold.": ["good_hold"],
        "Combo Move 4 locked! Hold.": ["good_hold"],
        "Awesome 5-move combo! Hold your final Gedan-barai.": ["good_hold"],
        "Incredible! You completed Moves 1 through 5 and the full combination!": ["done_all"],
    ]

    private static let nameIDs: [String: String] = [
        "Gedan-barai": "name_gedan",
        "Chudan Oi-zuki": "name_oizuki",
        "Age-uke": "name_ageuke",
    ]

    /// The short lines for one of the coach's lines, or nil if it has none
    /// (camera errors and the like, which are shown as they are).
    static func ids(for english: String) -> [String]? {
        if let ids = map[english] { return ids }
        for (name, id) in nameIDs {
            if english == "\(name). Face the camera in Yoi." { return [id, "yoi"] }
            if english == "Great work! You finished \(name)." { return ["done"] }
            if english.hasPrefix("\(name). ") {
                // "<name>. <first instruction>" for buttons that don't start in Yoi.
                let rest = String(english.dropFirst(name.count + 2))
                return [id] + (map[rest] ?? [])
            }
        }
        return nil
    }

    /// What to show on screen for one of the coach's lines, in the app's language.
    static func shown(_ english: String, arabic: Bool) -> String {
        guard let ids = ids(for: english), !ids.isEmpty else {
            return arabic ? CoachArabic.text(for: english) : english
        }
        // On screen the move name is the screen title, so leave it out of the instruction.
        let body = ids.filter { !$0.hasPrefix("name_") }
        return (body.isEmpty ? ids : body)
            .compactMap { byID[$0].map { arabic ? $0.ar : $0.en } }
            .joined(separator: "\n")
    }
}
