package Rendering.GUI;

import mamFiles.CCFileFormatException;
import mamFiles.MaMCCFileReader;
import mamFiles.MaMSprite;

import java.util.HashSet;
import java.util.Set;

/**
 * Created by duckman on 31/05/17.
 *
 * Icons, fonts, and other things needed for GUI elements.
 */
public class GUIGraphicsSet
{

    protected MaMCCFileReader ccFile;
    private final Set<String> failedFiles = new HashSet<>();

    protected MaMSprite btnBankDeposit;
    protected MaMSprite btnBankWithdraw;
    protected MaMSprite btnCloseDialog;
    protected MaMSprite btnYes;
    protected MaMSprite btnNo;

    protected MaMSprite btnShootAction;
    protected MaMSprite btnCastAction;
    protected MaMSprite btnRestAction;
    protected MaMSprite btnBashAction;
    protected MaMSprite btnDismssAction;
    protected MaMSprite btnQuestsAction;
    protected MaMSprite btnViewMapAction;
    protected MaMSprite btnViewTimeAction;
    protected MaMSprite btnViewPartyAction;
    protected MaMSprite btnMrWizardAction;
    protected MaMSprite btnTurnLeftAction;
    protected MaMSprite btnMoveForwardAction;
    protected MaMSprite btnTurnRightAction;
    protected MaMSprite btnMoveLeftAction;
    protected MaMSprite btnMoveBackAction;
    protected MaMSprite btnMoveRightAction;

    protected MaMSprite icnStatStr, icnStatInt, icnStatChr, icnStatEnd,
            icnStatSpeed, icnStatAcy, icnStatLuck, icnStatAge,
            icnStatLvL, icnStatAC, icnStatHP, icnStatSP, icnStatRes,
            icnStatSkills, icnStatAwards, icnStatXP,
            icnStatGold, icnStatGems, icnStatFood,
            icnStatCondition;

    protected MaMSprite btnPlayerDlgItem, btnPlayerDlgQuick, btnPlayerExchange, btnPlayerDlgExit;

    public GUIGraphicsSet(MaMCCFileReader ccFile) throws CCFileFormatException {
        this.ccFile = ccFile;

        btnBankDeposit = frames("BANK.ICN", "bankDeposit", 0, 2);
        btnBankWithdraw = frames("BANK.ICN", "bankDeposit", 2, 2);

        btnCloseDialog = frames("ESC.ICN", "btnCloseDialog", 0, 2);
        btnYes = frames("CONFIRM.ICN", "btnYes", 0, 2);
        btnNo = frames("CONFIRM.ICN", "btnNo", 2, 2);

        btnShootAction = frames("MAIN.ICN", "btnShootAction", 0, 2);
        btnCastAction = frames("MAIN.ICN", "btnCastAction", 2, 2);
        btnRestAction = frames("MAIN.ICN", "btnRestAction", 4, 2);
        btnBashAction = frames("MAIN.ICN", "btnBashAction", 6, 2);
        btnDismssAction = frames("MAIN.ICN", "btnDismssAction", 8, 2);
        btnQuestsAction = frames("MAIN.ICN", "btnQuestsAction", 10, 2);
        btnViewMapAction = frames("MAIN.ICN", "btnViewMapAction", 12, 2);
        btnViewTimeAction = frames("MAIN.ICN", "btnViewTimeAction", 14, 2);
        btnViewPartyAction = frames("MAIN.ICN", "btnViewPartyAction", 16, 2);
        btnMrWizardAction = frames("MAIN.ICN", "btnMrWizardAction", 18, 2);
        btnTurnLeftAction = frames("MAIN.ICN", "btnTurnLeftAction", 20, 2);
        btnMoveForwardAction = frames("MAIN.ICN", "btnMoveForwardAction", 22, 2);
        btnTurnRightAction = frames("MAIN.ICN", "btnTurnRightAction", 24, 2);
        btnMoveLeftAction = frames("MAIN.ICN", "btnMoveLeftAction", 26, 2);
        btnMoveBackAction = frames("MAIN.ICN", "btnMoveBackAction", 28, 2);
        btnMoveRightAction = frames("MAIN.ICN", "btnMoveRightAction", 30, 2);

        int i = 0;
        icnStatStr             = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatInt             = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatChr             = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatEnd             = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatSpeed           = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatAcy             = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatLuck            = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatAge             = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatLvL             = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatAC              = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatHP              = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatSP              = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatRes             = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatSkills          = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatAwards          = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatXP              = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatGold            = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatGems            = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatFood            = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        icnStatCondition       = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        btnPlayerDlgItem       = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        btnPlayerDlgQuick      = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        btnPlayerExchange      = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
        btnPlayerDlgExit       = frames("VIEW.ICN", "PLR_DLG_"+i, i*2, 2); i++;
    }

    /**
     * Frames from one of the GUI sprite files, or null if it can't be loaded (e.g. MM3, whose data
     * does not have the Xeen GUI sprites). Buttons with a null sprite fall back to text.
     * A file that fails is logged once and not tried again.
     */
    protected MaMSprite frames(String fileName, String newName, int start, int length) {
        if (failedFiles.contains(fileName)) {
            return null;
        }
        try {
            MaMSprite sprite = ccFile.getSprite(fileName);
            if (sprite == null) {
                throw new CCFileFormatException("sprite not found");
            }
            return sprite.subSetOfFrames(newName, start, length);
        } catch (CCFileFormatException | RuntimeException e) {
            failedFiles.add(fileName);
            System.err.println("GUI sprites: skipping " + fileName + " (" + e.getMessage() + ")");
            return null;
        }
    }


    //------------------------------------------------------------------------------------------------------------------
    // A Bazillion Getters
    //------------------------------------------------------------------------------------------------------------------

    public MaMSprite getBtnBankDeposit() {
        return btnBankDeposit;
    }

    public MaMSprite getBtnBankWithdraw() {
        return btnBankWithdraw;
    }

    public MaMSprite getBtnCloseDialog() {
        return btnCloseDialog;
    }

    public MaMSprite getBtnYes() {
        return btnYes;
    }

    public MaMSprite getBtnNo() {
        return btnNo;
    }

    public MaMSprite getBtnShootAction() {
        return btnShootAction;
    }

    public MaMSprite getBtnCastAction() {
        return btnCastAction;
    }

    public MaMSprite getBtnRestAction() {
        return btnRestAction;
    }

    public MaMSprite getBtnBashAction() {
        return btnBashAction;
    }

    public MaMSprite getBtnDismssAction() {
        return btnDismssAction;
    }

    public MaMSprite getBtnQuestsAction() {
        return btnQuestsAction;
    }

    public MaMSprite getBtnViewMapAction() {
        return btnViewMapAction;
    }

    public MaMSprite getBtnViewTimeAction() {
        return btnViewTimeAction;
    }

    public MaMSprite getBtnViewPartyAction() {
        return btnViewPartyAction;
    }

    public MaMSprite getBtnMrWizardAction() {
        return btnMrWizardAction;
    }

    public MaMSprite getBtnTurnLeftAction() {
        return btnTurnLeftAction;
    }

    public MaMSprite getBtnMoveForwardAction() {
        return btnMoveForwardAction;
    }

    public MaMSprite getBtnTurnRightAction() {
        return btnTurnRightAction;
    }

    public MaMSprite getBtnMoveLeftAction() {
        return btnMoveLeftAction;
    }

    public MaMSprite getBtnMoveBackAction() {
        return btnMoveBackAction;
    }

    public MaMSprite getBtnMoveRightAction() {
        return btnMoveRightAction;
    }

    public MaMSprite getIcnStatStr() {
        return icnStatStr;
    }

    public MaMSprite getIcnStatInt() {
        return icnStatInt;
    }

    public MaMSprite getIcnStatChr() {
        return icnStatChr;
    }

    public MaMSprite getIcnStatEnd() {
        return icnStatEnd;
    }

    public MaMSprite getIcnStatSpeed() {
        return icnStatSpeed;
    }

    public MaMSprite getIcnStatAcy() {
        return icnStatAcy;
    }

    public MaMSprite getIcnStatLuck() {
        return icnStatLuck;
    }

    public MaMSprite getIcnStatAge() {
        return icnStatAge;
    }

    public MaMSprite getIcnStatLvL() {
        return icnStatLvL;
    }

    public MaMSprite getIcnStatAC() {
        return icnStatAC;
    }

    public MaMSprite getIcnStatHP() {
        return icnStatHP;
    }

    public MaMSprite getIcnStatSP() {
        return icnStatSP;
    }

    public MaMSprite getIcnStatRes() {
        return icnStatRes;
    }

    public MaMSprite getIcnStatSkills() {
        return icnStatSkills;
    }

    public MaMSprite getIcnStatAwards() {
        return icnStatAwards;
    }

    public MaMSprite getIcnStatXP() {
        return icnStatXP;
    }

    public MaMSprite getIcnStatGold() {
        return icnStatGold;
    }

    public MaMSprite getIcnStatGems() {
        return icnStatGems;
    }

    public MaMSprite getIcnStatFood() {
        return icnStatFood;
    }

    public MaMSprite getIcnStatCondition() {
        return icnStatCondition;
    }

    public MaMSprite getBtnPlayerDlgItem() {
        return btnPlayerDlgItem;
    }

    public MaMSprite getBtnPlayerDlgQuick() {
        return btnPlayerDlgQuick;
    }

    public MaMSprite getBtnPlayerExchange() {
        return btnPlayerExchange;
    }

    public MaMSprite getBtnPlayerDlgExit() {
        return btnPlayerDlgExit;
    }
}
