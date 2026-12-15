use anchor_lang::prelude::*;

declare_id!("Amwjwj86SPfXv2adnpWwgxJ3apGBYNVY4XWMBVRZLYbF");

#[program]
pub mod voting {
    use super::*;

    /// Opens a poll. The signer becomes its authority.
    pub fn initialize_poll(
        ctx: Context<InitializePoll>,
        poll_id: u64,
        description: String,
        start: u64,
        end: u64,
    ) -> Result<()> {
        let poll = &mut ctx.accounts.poll;
        poll.id = poll_id;
        poll.description = description;
        poll.start = start;
        poll.end = end;
        poll.candidate_count = 0;
        poll.authority = ctx.accounts.authority.key();
        emit!(PollCreated {
            poll_id,
            authority: poll.authority,
            end,
        });
        Ok(())
    }

    /// Adds a candidate. Only the poll's authority may do this.
    pub fn add_candidate(ctx: Context<AddCandidate>, poll_id: u64, name: String) -> Result<()> {
        let candidate = &mut ctx.accounts.candidate;
        candidate.poll_id = poll_id;
        candidate.name = name.clone();
        candidate.votes = 0;
        ctx.accounts.poll.candidate_count += 1;
        emit!(CandidateAdded { poll_id, name });
        Ok(())
    }

    /// Votes for a candidate while the poll is open.
    pub fn vote(ctx: Context<Vote>, poll_id: u64, candidate_name: String) -> Result<()> {
        let now = Clock::get()?.unix_timestamp as u64;
        let poll = &ctx.accounts.poll;
        require!(
            now >= poll.start && now <= poll.end,
            VotingError::PollNotActive
        );
        ctx.accounts.candidate.votes += 1;
        emit!(VoteCast {
            poll_id,
            candidate: candidate_name,
            voter: ctx.accounts.voter.key(),
        });
        Ok(())
    }
}

#[derive(Accounts)]
#[instruction(poll_id: u64)]
pub struct InitializePoll<'info> {
    #[account(mut)]
    pub authority: Signer<'info>,
    #[account(
        init,
        payer = authority,
        space = 8 + Poll::INIT_SPACE,
        seeds = [b"poll", poll_id.to_le_bytes().as_ref()],
        bump
    )]
    pub poll: Account<'info, Poll>,
    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
#[instruction(poll_id: u64, name: String)]
pub struct AddCandidate<'info> {
    #[account(mut)]
    pub authority: Signer<'info>,
    #[account(
        mut,
        has_one = authority,
        seeds = [b"poll", poll_id.to_le_bytes().as_ref()],
        bump
    )]
    pub poll: Account<'info, Poll>,
    #[account(
        init,
        payer = authority,
        space = 8 + Candidate::INIT_SPACE,
        seeds = [poll_id.to_le_bytes().as_ref(), name.as_ref()],
        bump
    )]
    pub candidate: Account<'info, Candidate>,
    pub system_program: Program<'info, System>,
}

#[derive(Accounts)]
#[instruction(poll_id: u64, candidate_name: String)]
pub struct Vote<'info> {
    pub voter: Signer<'info>,
    #[account(seeds = [b"poll", poll_id.to_le_bytes().as_ref()], bump)]
    pub poll: Account<'info, Poll>,
    #[account(
        mut,
        seeds = [poll_id.to_le_bytes().as_ref(), candidate_name.as_ref()],
        bump
    )]
    pub candidate: Account<'info, Candidate>,
}

#[account]
#[derive(InitSpace)]
pub struct Poll {
    pub id: u64,
    #[max_len(280)]
    pub description: String,
    /// Unix seconds.
    pub start: u64,
    /// Unix seconds.
    pub end: u64,
    pub candidate_count: u64,
    /// The poll's creator.
    pub authority: Pubkey,
}

#[account]
#[derive(InitSpace)]
pub struct Candidate {
    pub poll_id: u64,
    #[max_len(32)]
    pub name: String,
    pub votes: u64,
}

#[event]
pub struct PollCreated {
    pub poll_id: u64,
    pub authority: Pubkey,
    pub end: u64,
}

#[event]
pub struct CandidateAdded {
    pub poll_id: u64,
    pub name: String,
}

#[event]
pub struct VoteCast {
    pub poll_id: u64,
    pub candidate: String,
    pub voter: Pubkey,
}

#[error_code]
pub enum VotingError {
    #[msg("Poll is not active")]
    PollNotActive,
}
