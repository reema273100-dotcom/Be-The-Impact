import Foundation

/// Arabic for the coach (ZenkutsuCoach). The coach is written in English; when the app
/// language is Arabic, each English line is shown and spoken in Arabic, and the lines
/// that Yara recorded are played from her recordings instead of the iPhone voice.
enum CoachArabic {
    /// Recorded clips (in Coach Audio, .mp3), keyed by the English line they replace.
    /// Matched by file name and recording order: please listen and check.
    static let clips: [String: String] = [
        "Stand straight in Yoi facing the camera.": "yoi",
        "Move 1. Turn left into Zenkutsu-dachi, left front stance, and prepare your left foot forward.": "move_zenkutsu-dachi",
        "Gedan-barai! Left downward block. Angle your left arm down at 45 degrees and pull your right hikite to your hip.": "move_Gedan-barai",
        "Chudan Oi-zuki! Right lunge punch straight forward at chest height, left hikite to your hip.": "move_oi_zuki",
        "Gedan-barai! Right downward block. Bend your front right knee and lock your back left leg.": "move_gedan_barai",
        "Chudan Oi-zuki! Left lunge punch straight forward at chest height, right hikite to your hip.": "move2_oi_zuki2mp3",
        "Gedan-barai! Left downward block. Bend your front left knee and lock your back right leg.": "move2_gedan_barai",
        "Move 6. Step right forward into Zenkutsu-dachi with right Age-uke rising block.": "move_age_uke",
        "Move 7. Step left forward with left Age-uke rising block.": "move2_age_uke",
        "Move 8. Step right forward with right Age-uke rising block.": "move3_age_uke_kiai",
    ]

    static let moveNames: [String: String] = [
        "Gedan-barai": "غيدان باراي",
        "Chudan Oi-zuki": "تشودان أوي زوكي",
        "Age-uke": "آغي أوكي",
    ]

    /// The Arabic for a line, including the lines built from a move's name.
    static func text(for english: String) -> String {
        if let arabic = lines[english] { return arabic }
        for (name, arabic) in moveNames {
            if english == "\(name). Face the camera in Yoi." { return "\(arabic). قف مواجهًا الكاميرا في وضع يوي." }
            if english == "Great work! You finished \(name)." { return "أحسنت! أنهيت \(arabic)." }
            if english == name.uppercased() + " COMPLETE" { return "انتهى \(arabic)" }
        }
        return english
    }

    /// Step titles shown in the coach's box.
    static func title(for english: String) -> String {
        titles[english] ?? text(for: english)
    }

    /// "Target > 138°" and similar.
    static func hint(for english: String) -> String {
        english.replacingOccurrences(of: "Target", with: "الهدف")
    }

    private static let titles: [String: String] = [
        "READY POSITION (YOI)": "وضع الاستعداد (يوي)",
        "MOVE 1 (1/4): ZENKUTSU-DACHI LEFT": "الحركة 1 (1/4): زنكتسو داتشي يسار",
        "MOVE 1 (2/4): BEND FRONT KNEE": "الحركة 1 (2/4): اثنِ الركبة الأمامية",
        "MOVE 1 (3/4): LOCK BACK LEG": "الحركة 1 (3/4): شُدّ الساق الخلفية",
        "MOVE 1 (4/4): GEDAN-BARAI (LEFT)": "الحركة 1 (4/4): غيدان باراي (يسار)",
        "MOVE 2 (1/3): STEP RIGHT FORWARD": "الحركة 2 (1/3): تقدّم بالقدم اليمنى",
        "MOVE 2 (2/3): ZENKUTSU-DACHI RIGHT": "الحركة 2 (2/3): زنكتسو داتشي يمين",
        "MOVE 2 (3/3): CHUDAN OI-ZUKI (RIGHT)": "الحركة 2 (3/3): تشودان أوي زوكي (يمين)",
        "MOVE 3 (1/2): TURN 180° RIGHT": "الحركة 3 (1/2): استدر 180° لليمين",
        "MOVE 3 (2/2): GEDAN-BARAI (RIGHT)": "الحركة 3 (2/2): غيدان باراي (يمين)",
        "MOVE 4 (1/2): STEP LEFT FORWARD": "الحركة 4 (1/2): تقدّم بالقدم اليسرى",
        "MOVE 4 (2/2): CHUDAN OI-ZUKI (LEFT)": "الحركة 4 (2/2): تشودان أوي زوكي (يسار)",
        "MOVE 5 (1/2): TURN 90° LEFT (FRONT)": "الحركة 5 (1/2): استدر 90° لليسار (للأمام)",
        "MOVE 5 (2/2): GEDAN-BARAI (LEFT)": "الحركة 5 (2/2): غيدان باراي (يسار)",
        "MOVE 6: AGE-UKE (RIGHT)": "الحركة 6: آغي أوكي (يمين)",
        "MOVE 7: AGE-UKE (LEFT)": "الحركة 7: آغي أوكي (يسار)",
        "MOVE 8: AGE-UKE (RIGHT)": "الحركة 8: آغي أوكي (يمين)",
        "HEIAN SHODAN MOVES 1–8 COMPLETE": "اكتملت الحركات 1–8 من هيان شودان",
        "Left Knee": "الركبة اليسرى",
        "Right Knee": "الركبة اليمنى",
        "Left Front Knee": "الركبة اليسرى الأمامية",
        "Right Front Knee": "الركبة اليمنى الأمامية",
        "Left Back Knee": "الركبة اليسرى الخلفية",
        "Right Back Knee": "الركبة اليمنى الخلفية",
    ]

    private static let lines: [String: String] = [
        "Face the camera in Yoi and step back until your full body is visible.": "قف مواجهًا الكاميرا في وضع يوي، وتراجع حتى يظهر جسمك كاملًا.",
        "Face the camera in Yoi.": "قف مواجهًا الكاميرا في وضع يوي.",
        "Starting over. Face the camera in Yoi.": "نبدأ من جديد. قف مواجهًا الكاميرا في وضع يوي.",
        "Step back until your whole body is in view.": "تراجع للخلف حتى يظهر جسمك كاملًا.",
        "Step back slightly so your feet stay in view.": "تراجع قليلًا حتى تظهر قدماك.",
        "Stand straight in Yoi facing the camera.": "قف مستقيمًا في وضع يوي مواجهًا الكاميرا.",
        "I see you in Yoi. Hold still.": "أراك في وضع يوي. اثبت مكانك.",
        "Move 1. Turn left into Zenkutsu-dachi, left front stance, and prepare your left foot forward.": "الحركة الأولى. استدر لليسار إلى زنكتسو داتشي، الوقفة الأمامية اليسرى، وجهّز قدمك اليسرى للأمام.",
        "Turn your shoulders and hips 90 degrees to your left.": "أدر كتفيك ووركيك 90 درجة لليسار.",
        "Turn your head and face left to look over your left shoulder.": "أدر رأسك ووجهك لليسار وانظر فوق كتفك الأيسر.",
        "Step your left foot forward into Zenkutsu-dachi.": "تقدّم بقدمك اليسرى إلى زنكتسو داتشي.",
        "Good left turn and step! Hold right there.": "استدارة وخطوة جيدة لليسار! اثبت هنا.",
        "Now bend your front left knee forward.": "الآن اثنِ ركبتك اليسرى الأمامية للأمام.",
        "Keep your face turned left looking over your front foot.": "أبقِ وجهك لليسار وانظر فوق قدمك الأمامية.",
        "Bend your front left knee a bit more.": "اثنِ ركبتك اليسرى الأمامية أكثر قليلًا.",
        "Too deep—come up a little bit.": "منخفض جدًا، ارتفع قليلًا.",
        "Nice front knee bend. Hold.": "ثني جميل للركبة الأمامية. اثبت.",
        "Now straighten your back right leg.": "الآن افرد ساقك اليمنى الخلفية.",
        "Keep your front left knee bent.": "أبقِ ركبتك اليسرى الأمامية مثنية.",
        "Straighten your back right leg behind you.": "افرد ساقك اليمنى الخلفية خلفك.",
        "Stance looks good! Now set your hands.": "الوقفة ممتازة! الآن ضع يديك.",
        "Gedan-barai! Left downward block. Angle your left arm down at 45 degrees and pull your right hikite to your hip.": "غيدان باراي! صدّة سفلية باليسرى. وجّه ذراعك اليسرى للأسفل بزاوية 45 درجة واسحب هيكيتي اليمنى إلى وركك.",
        "Keep your head and face looking left over your block.": "أبقِ رأسك ووجهك لليسار فوق الصدّة.",
        "Keep your back right leg straight.": "أبقِ ساقك اليمنى الخلفية مستقيمة.",
        "Angle your left arm forward and down at about 45 degrees.": "وجّه ذراعك اليسرى للأمام وللأسفل بزاوية 45 درجة تقريبًا.",
        "Pull your right hikite back tight onto your right hip.": "اسحب هيكيتي اليمنى بقوة إلى وركك الأيمن.",
        "Strong Gedan-barai! Hold Move 1.": "غيدان باراي قوية! اثبت في الحركة الأولى.",
        "Move 2. Stay facing left and step your right foot forward into Zenkutsu-dachi.": "الحركة الثانية. ابقَ متجهًا لليسار وتقدّم بقدمك اليمنى إلى زنكتسو داتشي.",
        "Move 2. Turn to face left and step your right foot forward into Zenkutsu-dachi.": "الحركة الثانية. اتجه لليسار وتقدّم بقدمك اليمنى إلى زنكتسو داتشي.",
        "Keep your face turned left as you step your right foot forward.": "أبقِ وجهك لليسار وأنت تتقدّم بقدمك اليمنى.",
        "Step your right foot forward past your left foot.": "تقدّم بقدمك اليمنى أمام قدمك اليسرى.",
        "Good right step facing left! Hold.": "خطوة يمنى جيدة باتجاه اليسار! اثبت.",
        "Bend your front right knee and lock your back left leg.": "اثنِ ركبتك اليمنى الأمامية وشُدّ ساقك اليسرى الخلفية.",
        "Keep looking left over your front right knee.": "استمر بالنظر لليسار فوق ركبتك اليمنى الأمامية.",
        "Bend your front right knee forward.": "اثنِ ركبتك اليمنى الأمامية للأمام.",
        "Too deep—raise your hips slightly.": "منخفض جدًا، ارفع وركيك قليلًا.",
        "Straighten your back left leg behind you.": "افرد ساقك اليسرى الخلفية خلفك.",
        "Great Zenkutsu-dachi! Hold.": "زنكتسو داتشي رائعة! اثبت.",
        "Chudan Oi-zuki! Right lunge punch straight forward at chest height, left hikite to your hip.": "تشودان أوي زوكي! لكمة يمنى مستقيمة للأمام بمستوى الصدر، وهيكيتي اليسرى إلى وركك.",
        "Keep your face and eyes looking left along your punch.": "أبقِ وجهك وعينيك لليسار باتجاه لكمتك.",
        "Keep your front right knee bent.": "أبقِ ركبتك اليمنى الأمامية مثنية.",
        "Keep your back left leg straight.": "أبقِ ساقك اليسرى الخلفية مستقيمة.",
        "Extend your right Oi-zuki straight forward at chest height.": "مدّ أوي زوكي اليمنى مستقيمة للأمام بمستوى الصدر.",
        "Pull your left hikite back onto your left hip.": "اسحب هيكيتي اليسرى إلى وركك الأيسر.",
        "Keep your chest upright.": "أبقِ صدرك مستقيمًا.",
        "Strong Oi-zuki! Hold steady.": "أوي زوكي قوية! اثبت.",
        "Move 3. Turn 180 degrees to your right into Zenkutsu-dachi with your right foot forward.": "الحركة الثالثة. استدر 180 درجة لليمين إلى زنكتسو داتشي وقدمك اليمنى للأمام.",
        "Turn 180 degrees to your right and step your right foot forward.": "استدر 180 درجة لليمين وتقدّم بقدمك اليمنى.",
        "Good 180-degree right turn! Hold.": "استدارة جيدة 180 درجة لليمين! اثبت.",
        "Gedan-barai! Right downward block. Bend your front right knee and lock your back left leg.": "غيدان باراي! صدّة سفلية باليمنى. اثنِ ركبتك اليمنى الأمامية وشُدّ ساقك اليسرى الخلفية.",
        "Angle your right arm forward and down at about 45 degrees.": "وجّه ذراعك اليمنى للأمام وللأسفل بزاوية 45 درجة تقريبًا.",
        "Pull your left hikite tight onto your left hip.": "اسحب هيكيتي اليسرى بقوة إلى وركك الأيسر.",
        "Strong Move 3 Gedan-barai! Hold.": "غيدان باراي قوية في الحركة الثالثة! اثبت.",
        "Move 4. Stay facing right and step your left foot forward into Zenkutsu-dachi.": "الحركة الرابعة. ابقَ متجهًا لليمين وتقدّم بقدمك اليسرى إلى زنكتسو داتشي.",
        "Move 4. Turn to face right and step your left foot forward into Zenkutsu-dachi.": "الحركة الرابعة. اتجه لليمين وتقدّم بقدمك اليسرى إلى زنكتسو داتشي.",
        "Keep facing right as you step your left foot forward.": "ابقَ متجهًا لليمين وأنت تتقدّم بقدمك اليسرى.",
        "Step your left foot forward past your right foot.": "تقدّم بقدمك اليسرى أمام قدمك اليمنى.",
        "Good left step facing right! Hold.": "خطوة يسرى جيدة باتجاه اليمين! اثبت.",
        "Chudan Oi-zuki! Left lunge punch straight forward at chest height, right hikite to your hip.": "تشودان أوي زوكي! لكمة يسرى مستقيمة للأمام بمستوى الصدر، وهيكيتي اليمنى إلى وركك.",
        "Keep looking right along your left punch.": "استمر بالنظر لليمين باتجاه لكمتك اليسرى.",
        "Bend your front left knee forward.": "اثنِ ركبتك اليسرى الأمامية للأمام.",
        "Too deep—come up slightly.": "منخفض جدًا، ارتفع قليلًا.",
        "Extend your left Oi-zuki straight forward at chest height.": "مدّ أوي زوكي اليسرى مستقيمة للأمام بمستوى الصدر.",
        "Pull your right hikite back onto your right hip.": "اسحب هيكيتي اليمنى إلى وركك الأيمن.",
        "Awesome Move 4 Oi-zuki! Hold steady.": "أوي زوكي رائعة في الحركة الرابعة! اثبت.",
        "Move 5. Turn 90 degrees left to face forward into Zenkutsu-dachi with your left foot forward.": "الحركة الخامسة. استدر 90 درجة لليسار لتواجه الأمام في زنكتسو داتشي وقدمك اليسرى للأمام.",
        "Turn 90° left to face forward and step your left foot into Zenkutsu-dachi.": "استدر 90 درجة لليسار لتواجه الأمام وتقدّم بقدمك اليسرى إلى زنكتسو داتشي.",
        "Good turn toward the front! Hold.": "استدارة جيدة نحو الأمام! اثبت.",
        "Gedan-barai! Left downward block. Bend your front left knee and lock your back right leg.": "غيدان باراي! صدّة سفلية باليسرى. اثنِ ركبتك اليسرى الأمامية وشُدّ ساقك اليمنى الخلفية.",
        "Great Move 5 Gedan-barai! Hold.": "غيدان باراي رائعة في الحركة الخامسة! اثبت.",
        "Move 6. Step right forward into Zenkutsu-dachi with right Age-uke rising block.": "الحركة السادسة. تقدّم باليمنى إلى زنكتسو داتشي مع صدّة آغي أوكي الصاعدة باليمنى.",
        "Raise your right forearm above your forehead with your elbow bent around 90 degrees.": "ارفع ساعدك الأيمن فوق جبهتك مع ثني المرفق نحو 90 درجة.",
        "Strong right Age-uke! Hold Move 6.": "آغي أوكي يمنى قوية! اثبت في الحركة السادسة.",
        "Move 7. Step left forward with left Age-uke rising block.": "الحركة السابعة. تقدّم باليسرى مع صدّة آغي أوكي الصاعدة باليسرى.",
        "Raise your left forearm above your forehead with your elbow bent around 90 degrees.": "ارفع ساعدك الأيسر فوق جبهتك مع ثني المرفق نحو 90 درجة.",
        "Pull your right hikite tight onto your right hip.": "اسحب هيكيتي اليمنى بقوة إلى وركك الأيمن.",
        "Strong left Age-uke! Hold Move 7.": "آغي أوكي يسرى قوية! اثبت في الحركة السابعة.",
        "Move 8. Step right forward with right Age-uke rising block.": "الحركة الثامنة. تقدّم باليمنى مع صدّة آغي أوكي الصاعدة باليمنى.",
        "Awesome Move 8 Age-uke! Hold.": "آغي أوكي رائعة في الحركة الثامنة! اثبت.",
        "Incredible! You completed Moves 1 through 8 of Heian Shodan!": "مذهل! أكملت الحركات من 1 إلى 8 من هيان شودان!",
        "Target > 138°": "الهدف > 138°",
        "Could not access iPhone camera.": "تعذّر الوصول إلى كاميرا الآيفون.",
        "Camera access denied. Enable it in Settings.": "تم رفض الوصول إلى الكاميرا. فعّله من الإعدادات.",
        "Camera access unavailable. Check iPhone Settings.": "الكاميرا غير متاحة. تحقق من إعدادات الآيفون.",
    ]
}
