import { emitter } from '@kit.BasicServicesKit';

export class EventBus {
  static readonly EVENT_BUDGET_EXCEED: number = 1001;

  static emitBudgetExceed(msg: string): void {
    let event: emitter.InnerEvent = {
      eventId: EventBus.EVENT_BUDGET_EXCEED,
      priority: emitter.EventPriority.HIGH
    };
    let data: emitter.EventData = {
      data: { msg: msg }
    };
    emitter.emit(event, data);
  }

  static onBudgetExceed(cb: (msg: string) => void): void {
    let event: emitter.InnerEvent = {
      eventId: EventBus.EVENT_BUDGET_EXCEED,
      priority: emitter.EventPriority.HIGH
    };
    emitter.on(event, (data: emitter.EventData) => {
      let payload = data.data as Record<string, Object>;
      let msg = payload['msg'] as string;
      cb(msg);
    });
  }

  static offBudgetExceed(): void {
    emitter.off(EventBus.EVENT_BUDGET_EXCEED);
  }
}
