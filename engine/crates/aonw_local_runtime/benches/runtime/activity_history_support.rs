use super::{map, report_with_setup, signature_bytes, turn_support};
use aonw_content::RulesetDefinition;
use aonw_contract_mapping::{
    ActivityQuery, encode_activity_history, encode_activity_record, query_activity,
};
use aonw_contracts::client::{
    CLIENT_API_VERSION, ClientEventDto, ClientOutcomeDto, ClientResponseBodyDto, ClientResponseDto,
};
use aonw_domain::StateRevision;
use aonw_projection::activity::history::{ActivityBatch, ActivityHistory, ActivityRecordData};
use aonw_projection::activity::{ActivityCategory, ActivitySubjectsView};

pub(super) fn benchmark() {
    let (runtime, actor, _) =
        turn_support::opened_turn_runtime(map(), RulesetDefinition::standard().clone(), 1);
    let before = *runtime.snapshot().expect("snapshot").stamp();
    let after = aonw_projection::SessionStamp {
        revision: StateRevision::new(1),
        ..before
    };
    for count in [0, 64, 2048] {
        let mut history = ActivityHistory::new(actor.clone(), before);
        history
            .append(ActivityBatch {
                recipient: actor.clone(),
                before,
                after,
                entries: (0..count)
                    .map(|index| ActivityRecordData {
                        turn: index / 4,
                        category: ActivityCategory::Other,
                        subjects: ActivitySubjectsView::default(),
                        event: ClientEventDto::PlayerTimedOut {
                            turn: index / 4,
                            player_id: actor.as_str().to_owned(),
                        },
                    })
                    .collect(),
            })
            .expect("history");
        report_with_setup(
            &format!("runtime_activity_page_{count}"),
            1,
            || (),
            |()| {
                let page = history.page(&actor, after, None, None).expect("page");
                assert_eq!(page.entries.len(), usize::try_from(count).unwrap().min(64));
                let entries: Vec<_> = page
                    .entries
                    .into_iter()
                    .map(encode_activity_record)
                    .collect();
                let json = serde_json::to_string(&entries).expect("page JSON");
                (signature_bytes(&json), json.len())
            },
        );
        report_with_setup(
            &format!("runtime_activity_timeline_{count}"),
            1,
            || (),
            |()| {
                let timeline = history.timeline(&actor, after).expect("timeline");
                assert_eq!(timeline.len(), usize::try_from(count).unwrap().div_ceil(4));
                let signature = timeline.iter().fold(0u64, |sum, point| {
                    sum.wrapping_mul(31)
                        .wrapping_add(u64::from(point.turn + point.other))
                });
                (signature, 0)
            },
        );
        report_with_setup(
            &format!("runtime_activity_archive_{count}"),
            1,
            || (),
            |()| {
                let json = encode_activity_history(&history)
                    .to_json()
                    .expect("archive");
                (signature_bytes(&json), json.len())
            },
        );
        benchmark_queries(&history, &actor, after, count);
    }
}

fn benchmark_queries(
    history: &ActivityHistory<ClientEventDto>,
    actor: &aonw_domain::PlayerId,
    after: aonw_projection::SessionStamp,
    count: u32,
) {
    for (name, query) in [
        (
            "page",
            ActivityQuery::History {
                expected_revision: 1,
                before_sequence: None,
                category: None,
            },
        ),
        (
            "timeline",
            ActivityQuery::Timeline {
                expected_revision: 1,
            },
        ),
    ] {
        report_with_setup(
            &format!("runtime_activity_query_{name}_{count}"),
            1,
            || (),
            |()| {
                let result =
                    query_activity(history, actor, after, count.div_ceil(4), query).expect("query");
                let json = ClientResponseDto {
                    api_version: CLIENT_API_VERSION,
                    outcome: ClientOutcomeDto::Success {
                        response: Box::new(ClientResponseBodyDto::Query { result }),
                    },
                }
                .to_json()
                .expect("response");
                (signature_bytes(&json), json.len())
            },
        );
    }
}
