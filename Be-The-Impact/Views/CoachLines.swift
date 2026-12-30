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
        // Voice commands
        ("commands", Line(ar: "تقدر تقول: ساعدني، عيد، التالي، أو وقف", en: "You can say: help, repeat, next, or stop")),
        ("not_caught", Line(ar: "ما فهمت عليك. قل ساعدني، عيد، التالي، أو وقف", en: "I didn't catch that. Say help, repeat, next, or stop")),
    ]

    static let byID: [String: Line] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0.line) })

    // MARK: - Shaden's lines → short lines
    /// Which short lines each of the coach's English lines becomes. Left and right are
    /// the user's own left and right, exactly as in her line.
    static let map: [String: [String]] = [
        // Ready / framing
        "I can't see you. Stand the phone up and step back three steps.": ["no_body"],
        "Your head is out of view. Step back a little.": ["head"],
        "Take a step to your right.": ["step_to_right"],
        "Take a step to your left.": ["step_to_left"],
        "I can see all of you now.": ["body_in_view"],
        "That move is done. Get ready for the new one.": ["next_move"],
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
