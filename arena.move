/// GUTSTOMPER on Sui: a shared top-10 leaderboard and a victory badge.
/// Scores come from the player's browser, so the checks here only reject
/// impossible values. They do not prove a run was played honestly.
module gutstomper::arena;

use sui::event;
use sui::table::{Self, Table};

const EBadRun: u64 = 1;
const MAX_ENTRIES: u64 = 10;
const MAX_SCORE: u64 = 30_000;
const MAX_KILLS: u64 = 40;

public struct Entry has store, copy, drop {
    player: address,
    score: u64,
    wave: u8,
    kills: u64,
    seconds: u64,
    won: bool,
}

public struct Leaderboard has key {
    id: UID,
    entries: vector<Entry>,
    badge_holders: Table<address, bool>,
    total_runs: u64,
}

/// Given once per address for breaking the Iron Keep.
public struct KeepBreaker has key, store {
    id: UID,
    score: u64,
    seconds: u64,
}

public struct RunSubmitted has copy, drop {
    entry: Entry,
}

fun init(ctx: &mut TxContext) {
    transfer::share_object(Leaderboard {
        id: object::new(ctx),
        entries: vector[],
        badge_holders: table::new(ctx),
        total_runs: 0,
    });
}

entry fun submit_run(
    board: &mut Leaderboard,
    score: u64,
    wave: u8,
    kills: u64,
    seconds: u64,
    won: bool,
    ctx: &mut TxContext,
) {
    assert!(wave >= 1 && wave <= 3, EBadRun);
    assert!(score <= MAX_SCORE && kills <= MAX_KILLS, EBadRun);
    assert!(!won || (wave == 3 && seconds >= 45), EBadRun);

    let player = ctx.sender();
    let run = Entry { player, score, wave, kills, seconds, won };
    board.total_runs = board.total_runs + 1;
    event::emit(RunSubmitted { entry: run });
    board.record(run);

    if (won && !board.badge_holders.contains(player)) {
        board.badge_holders.add(player, true);
        transfer::transfer(KeepBreaker { id: object::new(ctx), score, seconds }, player);
    };
}

/// Keeps one best entry per player, sorted from highest score down.
fun record(board: &mut Leaderboard, run: Entry) {
    let mut i = 0;
    while (i < board.entries.length()) {
        if (board.entries[i].player == run.player) {
            if (board.entries[i].score >= run.score) return;
            board.entries.remove(i);
            break
        };
        i = i + 1;
    };
    let mut at = 0;
    while (at < board.entries.length() && board.entries[at].score >= run.score) {
        at = at + 1;
    };
    board.entries.insert(run, at);
    if (board.entries.length() > MAX_ENTRIES) {
        board.entries.pop_back();
    };
}
