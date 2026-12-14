module OnlyCyberSkanks.Integrations

import OnlyCyberSkanks.Data.*

@if(ModuleExists("NightlyNow.Holo"))
import NightlyNow.Holo.*

// ============================================================================
// IN-GAME HOLO-PHONE SMS INTEGRATION FOR @V_Watch3r (via NightlyNow.Holo)
// Compiles cleanly whether or not NightlyNow.Holo is installed.
// ============================================================================

@if(ModuleExists("NightlyNow.Holo"))
public class OCSStalkerPhoneListener extends ContactHandler {
    private let m_player: wref<PlayerPuppet>;
    private let m_messenger: wref<MessengerDialogViewController>;
    private let m_typingDelay: Float;
    private let m_contactRegistered: Bool;

    public func Init(player: ref<PlayerPuppet>) -> Void {
        this.m_player = player;
        this.m_typingDelay = 2.0;
        this.m_contactRegistered = false;
    }

    public func EnsureRegistered(holo: ref<HoloSystem>) -> Void {
        if !this.m_contactRegistered && IsDefined(holo) {
            holo.AddContact(this);
            this.m_contactRegistered = true;
        }
    }

    public func Unregister(holo: ref<HoloSystem>) -> Void {
        if this.m_contactRegistered && IsDefined(holo) {
            holo.RemoveContact(this);
        }
        this.m_contactRegistered = false;
    }

    // Unique contact hash for @V_Watch3r
    public func GetHash() -> Int32 = 84910773;

    public func GetContactLocalizedName() -> String {
        return "@V_Watch3r";
    }

    // Returns the highest stage currently delivered to V's Holo-phone in strict sequential order.
    // Even if V's subs jump multiple stages at once, stages deliver one by one (1 -> 2 -> ... -> 8)
    // as V reads and replies to each one.
    private func GetDeliveredStage(stalker: ref<OnlyCyberSkanksStalkerSystem>) -> Int32 {
        if !IsDefined(stalker) {
            return 0;
        }
        let stage = stalker.GetStage();
        if stage <= 0 {
            return 0;
        }
        if stage >= 9 {
            return 9;
        }
        let notified = stalker.GetLastPhoneNotifiedStage();
        if notified <= 0 {
            return 1;
        }
        return Min(stage, notified);
    }

    private func HasUnreadStalkerText() -> Bool {
        if !IsDefined(this.m_player) {
            return false;
        }
        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(this.m_player.GetGame());
        if !IsDefined(stalker) {
            return false;
        }
        let delivered = this.GetDeliveredStage(stalker);
        return delivered >= 1 && delivered <= 8 && stalker.GetLastPhoneRepliedStage() < delivered;
    }

    public func CreateContactData(forMessages: Bool) -> ref<ContactData> {
        let contactData = new ContactData();
        let stalker = IsDefined(this.m_player) ? OnlyCyberSkanksStalkerSystem.GetInstance(this.m_player.GetGame()) : null;
        let delivered = this.GetDeliveredStage(stalker);
        let isPending = this.HasUnreadStalkerText();

        contactData.hash = this.GetHash();
        contactData.localizedName = this.GetContactLocalizedName();
        contactData.contactId = s"OCS_V_Watch3r";
        contactData.id = s"OCS_STALKER_CONTACT";
        contactData.avatarID = TDBID.IsValid(t"PhoneAvatars.OCS_V_Watch3r")
            ? t"PhoneAvatars.OCS_V_Watch3r"
            : t"PhoneAvatars.Avatar_Unknown";
        contactData.questRelated = (delivered == 8) || isPending;
        contactData.isCallable = false;

        if forMessages {
            contactData.type = MessengerContactType.SingleThread;
            contactData.lastMesssagePreview = IsDefined(stalker) ? stalker.GetPhonePreview(delivered) : "";
            if isPending {
                contactData.unreadMessegeCount = 1;
                ArrayInsert(contactData.unreadMessages, 0, 1);
            } else {
                contactData.unreadMessegeCount = 0;
            }
            contactData.playerIsLastSender = false;
        } else {
            contactData.type = MessengerContactType.Contact;
        }

        contactData.messagesCount = delivered > 0 ? delivered : 0;
        contactData.hasMessages = delivered > 0;
        contactData.playerCanReply = isPending;
        return contactData;
    }

    public func OnDialogOpen(messenger: wref<MessengerDialogViewController>) -> Bool {
        this.m_messenger = messenger;
        this.RefreshChat(true, false);
        this.m_messenger.m_scrollController.SetScrollPosition(1.0);
        return true;
    }

    public func RefreshChat(canReply: Bool, isTyping: Bool) -> Void {
        if !IsDefined(this.m_messenger) || !IsDefined(this.m_player) {
            return;
        }
        this.m_messenger.ClearMessages();
        this.m_messenger.ClearReplies();

        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(this.m_player.GetGame());
        if !IsDefined(stalker) {
            return;
        }
        let delivered = this.GetDeliveredStage(stalker);
        let repliedStage = stalker.GetLastPhoneRepliedStage();
        if delivered <= 0 {
            return;
        }

        let maxVisible = Min(delivered, 8);
        let s: Int32 = 1;
        while s <= maxVisible {
            this.m_messenger.AddMessage(stalker.GetStageMessage(s), MessageViewType.Received, "@V_Watch3r", true);
            let secondMsg = stalker.GetStageSecondMessage(s);
            if StrLen(secondMsg) > 0 {
                this.m_messenger.AddMessage(secondMsg, MessageViewType.Received, "@V_Watch3r", true);
            }
            if repliedStage >= s {
                this.m_messenger.AddMessage(stalker.GetPlayerReplyText(s), MessageViewType.Sent, "V", false);
                if !(s == repliedStage && isTyping) {
                    this.m_messenger.AddMessage(stalker.GetStalkerFollowupText(s), MessageViewType.Received, "@V_Watch3r", true);
                }
            }
            s += 1;
        }

        if delivered >= 9 {
            this.m_messenger.AddMessage(stalker.GetStageMessage(9), MessageViewType.Received, "NETWATCH // SYSTEM", true);
        } else if canReply && !isTyping && repliedStage < delivered {
            this.m_messenger.AddReply(delivered, stalker.GetPlayerReplyText(delivered), true, true, true);
        }
    }

    public func OnReplySelected(replyId: Int32) -> Void {
        if !IsDefined(this.m_player) {
            return;
        }
        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(this.m_player.GetGame());
        if IsDefined(stalker) {
            stalker.SetLastPhoneRepliedStage(replyId);
        }

        this.RefreshChat(false, true);

        if IsDefined(this.m_messenger) && IsDefined(this.m_messenger.m_delaySystem) {
            this.m_messenger.ShowTypingDots(this.GetContactLocalizedName());
            this.QueueTypingDelay(this.m_messenger.m_delaySystem, this.m_typingDelay, replyId);
        }
    }

    public func OnTypingFinished(replyId: Int32) -> Void {
        if IsDefined(this.m_messenger) {
            this.m_messenger.StopDotsAnimation();
            this.RefreshChat(true, false);
            this.m_messenger.m_scrollController.SetScrollPosition(1.0);
        }
    }

    public func CheckForNotifications() -> Void {
        if !IsDefined(this.m_player) {
            return;
        }
        let gi = this.m_player.GetGame();
        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(gi);
        if !IsDefined(stalker) {
            return;
        }
        let stage = stalker.GetStage();
        if !OCSSettings.IsStalkerEnabled(gi) || stage < 1 {
            let holoOff = HoloSystem.Get(this.m_player);
            if IsDefined(holoOff) {
                this.Unregister(holoOff);
            }
            return;
        }
        if stage > 9 {
            return;
        }

        let notified = stalker.GetLastPhoneNotifiedStage();
        let replied = stalker.GetLastPhoneRepliedStage();
        let nextToSend: Int32 = 0;

        if stage >= 9 && notified < 9 {
            // Showdown defeated -> immediately deliver closing NETWATCH termination notice
            nextToSend = 9;
        } else if notified < stage {
            // Deliver strictly ONE stage at a time in order (1 -> 2 -> ... -> 8),
            // waiting until V has read & replied to the previous stage before sending the next!
            let candidate = notified + 1;
            if candidate <= stage && (candidate == 1 || replied >= notified) {
                nextToSend = candidate;
            }
        }

        if nextToSend <= 0 {
            return;
        }

        let holo = HoloSystem.Get(this.m_player);
        if !IsDefined(holo) {
            return;
        }

        // Register contact ONCE when Stage 1+ is reached, then send push SMS notification
        this.EnsureRegistered(holo);
        stalker.SetLastPhoneNotifiedStage(nextToSend);
        let sender = nextToSend >= 9 ? "NETWATCH // SYSTEM" : this.GetContactLocalizedName();
        holo.SendPushNotification(this.GetHash(), sender, stalker.GetPhonePreview(nextToSend));
    }

    public func IsArcFullyNotified() -> Bool {
        if !IsDefined(this.m_player) {
            return false;
        }
        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(this.m_player.GetGame());
        return IsDefined(stalker) && stalker.GetStage() >= 9 && stalker.GetLastPhoneNotifiedStage() >= 9;
    }

    public func GetDesiredPollInterval() -> Float {
        if !IsDefined(this.m_player) {
            return 10.0;
        }
        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(this.m_player.GetGame());
        if !IsDefined(stalker) || stalker.GetStage() == 0 {
            return 10.0;
        }
        return 4.0;
    }
}

@if(ModuleExists("NightlyNow.Holo"))
public class OCSStalkerPhonePollCallback extends DelayCallback {
    public let controller: wref<NewHudPhoneGameController>;

    public func Call() -> Void {
        if IsDefined(this.controller) {
            this.controller.OnOCSStalkerPhonePoll();
        }
    }
}

@if(ModuleExists("NightlyNow.Holo"))
@addField(NewHudPhoneGameController)
private let m_ocsStalkerContact: ref<OCSStalkerPhoneListener>;

@if(ModuleExists("NightlyNow.Holo"))
@addField(NewHudPhoneGameController)
private let m_ocsStalkerPollDelayId: DelayID;

@if(ModuleExists("NightlyNow.Holo"))
@wrapMethod(NewHudPhoneGameController)
protected cb func OnInitialize() -> Bool {
    let result: Bool = wrappedMethod();
    let player = this.GetPlayerControlledObject() as PlayerPuppet;
    if IsDefined(player) {
        if !IsDefined(this.m_ocsStalkerContact) {
            this.m_ocsStalkerContact = new OCSStalkerPhoneListener();
            this.m_ocsStalkerContact.Init(player);
        }
        let stalker = OnlyCyberSkanksStalkerSystem.GetInstance(player.GetGame());
        let holo = HoloSystem.Get(player);
        if IsDefined(stalker) && OCSSettings.IsStalkerEnabled(player.GetGame()) && stalker.GetStage() >= 1 && IsDefined(holo) {
            this.m_ocsStalkerContact.EnsureRegistered(holo);
        }
        this.QueueNextOCSStalkerPoll();
    }
    return result;
}

@if(ModuleExists("NightlyNow.Holo"))
@wrapMethod(NewHudPhoneGameController)
protected cb func OnUninitialize() -> Bool {
    let result: Bool = wrappedMethod();
    let player = this.GetPlayerControlledObject() as PlayerPuppet;
    if IsDefined(player) {
        let holo = HoloSystem.Get(player);
        if IsDefined(this.m_ocsStalkerContact) {
            this.m_ocsStalkerContact.Unregister(holo);
        }
        this.StopOCSStalkerPoll();
    }
    return result;
}

@if(ModuleExists("NightlyNow.Holo"))
@addMethod(NewHudPhoneGameController)
private func QueueNextOCSStalkerPoll() -> Void {
    let player = this.GetPlayerControlledObject();
    if !IsDefined(player) {
        return;
    }
    if IsDefined(this.m_ocsStalkerContact) && this.m_ocsStalkerContact.IsArcFullyNotified() {
        return;
    }
    let interval = IsDefined(this.m_ocsStalkerContact) ? this.m_ocsStalkerContact.GetDesiredPollInterval() : 10.0;
    let cb = new OCSStalkerPhonePollCallback();
    cb.controller = this;
    this.m_ocsStalkerPollDelayId = GameInstance.GetDelaySystem(player.GetGame()).DelayCallback(cb, interval, false);
}

@if(ModuleExists("NightlyNow.Holo"))
@addMethod(NewHudPhoneGameController)
public func OnOCSStalkerPhonePoll() -> Void {
    if IsDefined(this.m_ocsStalkerContact) {
        this.m_ocsStalkerContact.CheckForNotifications();
    }
    this.QueueNextOCSStalkerPoll();
}

@if(ModuleExists("NightlyNow.Holo"))
@addMethod(NewHudPhoneGameController)
private func StopOCSStalkerPoll() -> Void {
    let player = this.GetPlayerControlledObject();
    if IsDefined(player) {
        GameInstance.GetDelaySystem(player.GetGame()).CancelDelay(this.m_ocsStalkerPollDelayId);
    }
}
