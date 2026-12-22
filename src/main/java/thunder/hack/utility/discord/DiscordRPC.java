package thunder.hack.utility.discord;

import com.sun.jna.Native;
import com.sun.jna.Library;
import org.slf4j.LoggerFactory;

public interface DiscordRPC extends Library {
    DiscordRPC INSTANCE = load();

    /**
     * Returns null when the native library cannot be loaded on this platform,
     * so that a missing Rich Presence never takes the game down.
     */
    private static DiscordRPC load() {
        try {
            return Native.load("discord-rpc", DiscordRPC.class);
        } catch (Throwable e) {
            LoggerFactory.getLogger("ThunderHack").warn("Discord Rich Presence is unavailable: {}", e.getMessage());
            return null;
        }
    }
    
    void Discord_UpdateHandlers(final DiscordEventHandlers p0);
    
    void Discord_UpdatePresence(final DiscordRichPresence p0);
    
    void Discord_Respond(final String p0, final int p1);
    
    void Discord_Register(final String p0, final String p1);
    
    void Discord_Shutdown();
    
    void Discord_UpdateConnection();
    
    void Discord_RegisterSteamGame(final String p0, final String p1);
    
    void Discord_RunCallbacks();
    
    void Discord_Initialize(final String p0, final DiscordEventHandlers p1, final boolean p2, final String p3);
    
    void Discord_ClearPresence();
}
