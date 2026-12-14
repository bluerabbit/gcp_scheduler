require "spec_helper"

describe GcpScheduler::Command do
  describe "#create" do
    it "http_headersがないジョブも作成できる" do
      command = GcpScheduler::Command.new(gcp_project: "project", region: "asia-northeast1")
      job     = { name: "Job", description: "desc", uri: "https://example.com", schedule: "0 9 * * *",
                  time_zone: "Asia/Tokyo", http_method: "POST" }
      allow(GcpScheduler::Scheduler).to receive(:scheduler_config_jobs).and_return([job])
      client = instance_double(Google::Cloud::Scheduler::V1::CloudScheduler::Client, create_job: nil)
      allow(command.scheduler).to receive(:client).and_return(client)

      expect { command.create(scheduler_file_path: "scheduler.yml") }.to output(/Created Job/).to_stdout
      expect(client).to have_received(:create_job).with(parent: command.scheduler.parent,
                                                        job:    hash_including(http_target: hash_including(headers: {})))
    end
  end
end
